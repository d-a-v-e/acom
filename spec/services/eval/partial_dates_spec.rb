# frozen_string_literal: true

require "rails_helper"

RSpec.describe Eval::PartialDates do
  it "parses a day-precision start from the perfect scenario" do
    result = described_class.new("2026-11-24")

    expect(result.date).to eq(Date.new(2026, 11, 24))
    expect(result.precision).to eq(:day)
  end

  it "parses a month-precision start used by the lost-precision scenario" do
    result = described_class.new("2026-11")

    expect(result.date).to eq(Date.new(2026, 11, 1))
    expect(result.precision).to eq(:month)
  end

  it "parses a month-precision open-span start from Sam's event" do
    result = described_class.new("2025-05")

    expect(result.precision).to eq(:month)
  end

  it "treats a nil end as open-ended" do
    result = described_class.new(nil)

    expect(result.open_ended?).to be(true)
  end

  it "rejects an impossible date" do
    expect { described_class.new("2026-13-28") }.to raise_error(Eval::PartialDates::InvalidDate)
  end

  it "parses a Date as day precision" do
    result = described_class.new(Date.new(2026, 11, 24))

    expect(result.precision).to eq(:day)
    expect(result.date).to eq(Date.new(2026, 11, 24))
  end
end
