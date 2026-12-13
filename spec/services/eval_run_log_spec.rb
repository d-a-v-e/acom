# frozen_string_literal: true

require "rails_helper"
require "tmpdir"

RSpec.describe EvalRunLog do
  it "appends a run and failure rows with a blank cause" do
    Dir.mktmpdir do |dir|
      log = described_class.new(root: Pathname.new(dir))
      log.append(
        run: {
          "run_id" => "run-1",
          "timestamp" => "2026-12-13T00:00:00Z",
          "git_sha" => "abc",
          "model" => "qwen2.5:14b",
          "prompt_hash" => "hash",
          "temperature" => "",
          "seed" => "",
          "tp" => 1,
          "fp" => 1,
          "fn" => 1,
          "precision" => 0.5,
          "recall" => 0.5,
          "f1" => 0.5,
          "fence_count" => 1,
          "parsed" => true
        },
        failures: [
          { "run_id" => "run-1", "predicted_vs_expected" => "{}", "cause" => "" }
        ]
      )

      runs = File.read(File.join(dir, "runs.csv"))
      failures = File.read(File.join(dir, "failures.csv"))

      expect(runs).to include("run-1")
      expect(runs).to include("qwen2.5:14b")
      expect(failures).to include("run-1")
      expect(failures.lines.last).to end_with(",\n").or end_with(",")
    end
  end
end
