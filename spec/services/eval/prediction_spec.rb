# frozen_string_literal: true

require "rails_helper"

RSpec.describe Eval::Prediction do
  it "returns no events for unparseable output" do
    result = described_class.parse("sorry, I can't")

    expect(result.events).to eq([])
  end

  it "recovers fenced predictions and marks that fences were present" do
    raw = "```json\n{\"events\":[{\"start_date\":\"2026-11-24\",\"end_date\":\"2026-11-27\",\"status\":\"occurred\"},{\"start_date\":\"2025-05\",\"end_date\":null,\"status\":\"ongoing\"}]}\n```"
    result = described_class.parse(raw)

    expect(result.events.size).to eq(2)
    expect(result.fence_counter).to eq(1)
  end

  it "drops an event with an impossible date and keeps the valid one" do
    events = [
      { "start_date" => "2026-13-28", "end_date" => "2026-11-27", "status" => "occurred" },
      { "start_date" => "2025-05", "end_date" => nil, "status" => "ongoing" }
    ]

    result = described_class.from_events(events)

    expect(result.events.size).to eq(1)
    expect(result.dropped).to eq(1)
  end
end
