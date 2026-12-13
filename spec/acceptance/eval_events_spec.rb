# frozen_string_literal: true

require "rails_helper"

RSpec.describe "eval events" do
  scenarios_path = Rails.root.join("spec/fixtures/evals/scenarios/scoring_scenarios.yml")
  data = YAML.safe_load_file(scenarios_path, permitted_classes: [ Date ], aliases: true)
  default_expected = data.fetch("expected")

  data.fetch("scenarios").each do |scenario|
    it scenario.fetch("name") do
      expected = scenario.fetch("expected", default_expected)
      result = if scenario.key?("raw")
        Eval::Scorer.call(expected: expected, raw: scenario.fetch("raw"))
      else
        Eval::Scorer.call(expected: expected, predicted: scenario.fetch("predicted"))
      end

      tp, fp, fn = scenario.fetch("tp_fp_fn")
      expect(result.tp).to eq(tp)
      expect(result.fp).to eq(fp)
      expect(result.fn).to eq(fn)
      expect(result.precision).to be_nil if scenario.key?("precision") && scenario["precision"].nil?
      expect(result.f1).to be_nil if scenario.key?("f1") && scenario["f1"].nil?
      expect(result.fence_counter).to eq(scenario.fetch("fence_counter")) if scenario.key?("fence_counter")
    end
  end
end
