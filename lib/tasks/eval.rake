# frozen_string_literal: true

require "digest"

namespace :eval do
  desc "Score extracted events for a synthetic fixture (default: entry_001)"
  task :events, [ :fixture_id ] => :environment do |_task, args|
    fixture_id = args[:fixture_id].presence || "entry_001"
    path = Rails.root.join("spec/fixtures/evals/#{fixture_id}.yml")

    abort "Fixture not found: #{path}" unless path.exist?

    data = YAML.safe_load_file(path, permitted_classes: [ Date ], aliases: true)
    raw = Extraction::Events.new.call(written_on: data.fetch("written_on"), body: data.fetch("body"))
    parsed = Eval::Prediction.parse(raw)
    result = Eval::Scorer.call(expected: data.fetch("expected").fetch("events"), raw: raw)

    puts "raw:"
    puts raw
    puts "recovered:"
    puts JSON.pretty_generate(parsed.events)
    puts "tp=#{result.tp} fp=#{result.fp} fn=#{result.fn}"
    puts "precision=#{result.precision.nil? ? "blank" : result.precision}"
    puts "recall=#{result.recall.nil? ? "blank" : result.recall}"
    puts "f1=#{result.f1.nil? ? "blank" : result.f1}"
    puts "fence_counter=#{result.fence_counter}"

    timestamp = Time.now.utc.iso8601
    git_sha = Dir.chdir(Rails.root) { `git rev-parse HEAD`.strip }
    run_id = "#{timestamp}-#{git_sha[0, 7]}"
    prompt_hash = Digest::SHA256.file(Rails.root.join("config/prompts/extract_events.md")).hexdigest

    EvalRunLog.new.append(
      run: {
        "run_id" => run_id,
        "timestamp" => timestamp,
        "git_sha" => git_sha,
        "model" => ENV.fetch("ACOM_LLM_MODEL", Llm::Provider::DEFAULT_MODEL),
        "prompt_hash" => prompt_hash,
        "temperature" => Llm::Provider.new.temperature,
        "seed" => Llm::Provider.new.seed,
        "tp" => result.tp,
        "fp" => result.fp,
        "fn" => result.fn,
        "precision" => result.precision,
        "recall" => result.recall,
        "f1" => result.f1,
        "fence_count" => result.fence_counter,
        "parsed" => result.parsed
      },
      failures: EvalRunLog.failure_rows(run_id, result)
    )
  end
end
