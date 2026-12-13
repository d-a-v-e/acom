# frozen_string_literal: true

require "rails_helper"

RSpec.describe Eval::Match do
  let(:pub) { { "start_date" => "2026-11-24", "end_date" => "2026-11-27", "status" => "occurred" } }
  let(:sam) { { "start_date" => "2025-05", "end_date" => nil, "status" => "ongoing" } }

  it "hits when the perfect scenario events are the same" do
    expect(described_class.hit?(pub, pub)).to be(true)
    expect(described_class.hit?(sam, sam)).to be(true)
  end

  it "misses when start precision differs" do
    predicted = pub.merge("start_date" => "2026-11")

    expect(described_class.hit?(predicted, pub)).to be(false)
  end

  it "misses when status differs" do
    predicted = sam.merge("status" => "occurred")

    expect(described_class.hit?(predicted, sam)).to be(false)
  end

  it "misses when an open end is closed" do
    predicted = sam.merge("end_date" => "2026-11-27")

    expect(described_class.hit?(predicted, sam)).to be(false)
  end
end
