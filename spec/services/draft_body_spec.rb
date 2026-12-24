# frozen_string_literal: true

require "rails_helper"

RSpec.describe DraftBody do
  describe "#render_prompt" do
    it "fills the written-on date, weekday, next week bounds and events" do
      prompt = described_class.new.render_prompt(
        written_on: "2026-11-27",
        events: [ { "summary" => "Went to the pub", "start_date" => "2026-11-27", "end_date" => "2026-11-27", "status" => "occurred" } ]
      )

      expect(prompt).to include("2026-11-27")
      expect(prompt).to include("Friday")
      expect(prompt).to include("2026-11-30")
      expect(prompt).to include("2026-12-06")
      expect(prompt).to include("Went to the pub")
      expect(prompt).not_to include("{{written_on}}")
      expect(prompt).not_to include("{{weekday}}")
      expect(prompt).not_to include("{{next_week_start}}")
      expect(prompt).not_to include("{{next_week_end}}")
      expect(prompt).not_to include("{{events}}")
    end
  end
end
