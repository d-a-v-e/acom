# frozen_string_literal: true

require "rails_helper"
require "digest"
require "json"
require "tmpdir"

RSpec.describe EvalRunLog do
  it "writes a snapshot whose texts and hashes match the source files and the CSV row" do
    Dir.mktmpdir do |dir|
      prompt_path = File.join(dir, "prompt.md")
      fixture_path = File.join(dir, "entry.yml")
      File.write(prompt_path, "prompt body\n")
      File.write(fixture_path, "id: entry_001\n")
      log_root = Pathname.new(dir).join("log")

      described_class.new(root: log_root).record(
        at: Time.utc(2026, 12, 14, 11, 35, 0),
        git_sha: "a042679deadbeef",
        git_dirty: false,
        model: "qwen2.5:14b",
        temperature: 0.2,
        seed: 1,
        prompt_path: prompt_path,
        fixture_id: "entry_001",
        fixture_path: fixture_path,
        raw_output: "raw model text",
        recovered_events: [ { "summary" => "kept" } ],
        result: score_result,
        thinking: "subtract three years"
      )

      run_id = "20261214T113500Z-a042679"
      snapshot_path = log_root.join("runs", "#{run_id}.json")
      payload = JSON.parse(File.read(snapshot_path))
      prompt_hash = Digest::SHA256.file(prompt_path).hexdigest
      fixture_hash = Digest::SHA256.file(fixture_path).hexdigest
      scorer_hash = Digest::SHA256.hexdigest(scorer_bytes)
      row = csv_row(log_root.join("runs.csv"))

      expect(File).to exist(snapshot_path)
      expect(payload.dig("prompt", "text")).to eq(File.read(prompt_path))
      expect(payload.dig("fixture", "text")).to eq(File.read(fixture_path))
      expect(payload.dig("prompt", "sha256")).to eq(prompt_hash)
      expect(payload.dig("fixture", "sha256")).to eq(fixture_hash)
      expect(payload.fetch("scorer_sha256")).to eq(scorer_hash)
      expect(row.fetch("prompt_hash")).to eq(prompt_hash)
      expect(row.fetch("fixture_hash")).to eq(fixture_hash)
      expect(row.fetch("scorer_hash")).to eq(scorer_hash)
      expect(row.fetch("run_id")).to eq(snapshot_path.basename(".json").to_s)
      expect(payload.dig("scores", "f1")).to eq(2 * 0.4 * 0.4 / 0.8)
      expect(payload.fetch("thinking")).to eq("subtract three years")
      expect(row.fetch("f1")).to eq("0.4")
      expect(row).not_to have_key("thinking")

      failures = File.read(log_root.join("failures.csv"))
      expect(failures.lines.drop(1)).to all(end_with(",\n"))
    end
  end

  def score_result
    Eval::Scorer::Result.new(
      tp: 1,
      fp: 1,
      fn: 1,
      precision: 0.5,
      recall: 0.5,
      f1: 2 * 0.4 * 0.4 / 0.8,
      fence_counter: 1,
      parsed: true,
      false_positives: [ { "summary" => "extra" } ],
      false_negatives: [ { "summary" => "missed" } ]
    )
  end

  def scorer_bytes
    Dir.glob(Rails.root.join("app/services/eval/*.rb").to_s).sort.map { |path| File.binread(path) }.join
  end

  def csv_row(path)
    header, data = File.read(path).lines.map(&:chomp)
    header.split(",").zip(data.split(",")).to_h
  end
end
