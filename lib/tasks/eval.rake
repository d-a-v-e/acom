# frozen_string_literal: true

namespace :eval do
  desc "Score extracted events for a synthetic fixture (default: entry_001)"
  task :events, [ :fixture_id ] => :environment do |_task, args|
    fixture_id = args[:fixture_id].presence || "entry_001"
    path = Rails.root.join("spec/fixtures/evals/#{fixture_id}.yml")

    abort "Fixture not found: #{path}" unless path.exist?

    data = YAML.safe_load_file(path, permitted_classes: [ Date ], aliases: true)
    provider = Llm::Provider.new
    raw = Extraction::Events.new(provider: provider).call(written_on: data.fetch("written_on"), body: data.fetch("body"))
    parsed = Eval::Prediction.parse(raw)
    result = Eval::Scorer.call(expected: data.fetch("expected").fetch("events"), raw: raw)

    if provider.thinking.present?
      puts "thinking:"
      puts provider.thinking
    end
    puts "raw:"
    puts raw
    puts "recovered:"
    puts JSON.pretty_generate(parsed.events)
    puts "tp=#{result.tp} fp=#{result.fp} fn=#{result.fn}"
    puts "precision=#{result.precision.nil? ? "blank" : result.precision}"
    puts "recall=#{result.recall.nil? ? "blank" : result.recall}"
    puts "f1=#{result.f1.nil? ? "blank" : result.f1}"
    puts "fence_counter=#{result.fence_counter}"

    git_sha, git_dirty = Dir.chdir(Rails.root) do
      sha = `git rev-parse HEAD`.strip
      dirty = !`git status --porcelain`.empty?
      [ sha, dirty ]
    end

    EvalRunLog.new.record(
      at: Time.now.utc,
      git_sha: git_sha,
      git_dirty: git_dirty,
      model: provider.model,
      temperature: provider.temperature,
      seed: provider.seed,
      prompt_path: Rails.root.join("config/prompts/extract_events.md"),
      fixture_id: fixture_id,
      fixture_path: path,
      raw_output: raw,
      recovered_events: parsed.events,
      result: result,
      thinking: provider.thinking
    )
  end
end
