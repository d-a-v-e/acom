# frozen_string_literal: true

require "rails_helper"
require "json"

RSpec.describe "entry_001 replay" do
  # The model's answer is frozen, so this catches changes to the parser, matcher, scorer or labels, but not a worse prompt or model.
  it "scores the saved entry_001 run at F1 0.8" do
    run = JSON.parse(File.read(Rails.root.join("evals/runs/20261217T173317Z-23ee3b5.json")))
    fixture = YAML.safe_load_file(
      Rails.root.join("spec/fixtures/evals/entry_001.yml"),
      permitted_classes: [ Date ],
      aliases: true
    )

    result = Eval::Scorer.call(expected: fixture.fetch("expected").fetch("events"), raw: run.fetch("raw_output"))

    expect(result.f1).to be_within(0.001).of(0.8)
  end
end
