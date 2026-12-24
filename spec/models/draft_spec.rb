# frozen_string_literal: true

require "rails_helper"

RSpec.describe Draft do
  def build_draft(**attrs)
    described_class.new(
      {
        submitter_name: "Sam",
        written_on: Date.new(2026, 11, 27),
        events: [
          { "summary" => "Went to the pub", "start_date" => "2026-11-27", "end_date" => "2026-11-27", "status" => "occurred" }
        ]
      }.merge(attrs)
    )
  end

  it "accepts partial dates and a blank ongoing end" do
    draft = build_draft(
      events: [
        { "summary" => "Started a business", "start_date" => "2025-05", "end_date" => "", "status" => "ongoing" }
      ]
    )

    expect(draft).to be_valid
    expect(draft.events.first["end_date"]).to be_nil
  end

  it "rejects an occurred event with no end date" do
    draft = build_draft(
      events: [
        { "summary" => "Trip to Rome", "start_date" => "2027-06", "end_date" => "", "status" => "planned" }
      ]
    )

    expect(draft).not_to be_valid
  end
end
