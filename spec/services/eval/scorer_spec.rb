# frozen_string_literal: true

require "rails_helper"

RSpec.describe Eval::Scorer do
  let(:pub) { { "start_date" => "2026-11-24", "end_date" => "2026-11-27", "status" => "occurred" } }
  let(:sam) { { "start_date" => "2025-05", "end_date" => nil, "status" => "ongoing" } }
  let(:expected) { [ pub, sam ] }

  it "scores a perfect match as 2, 0, 0" do
    result = described_class.call(expected: expected, predicted: [ pub, sam ])

    expect([ result.tp, result.fp, result.fn ]).to eq([ 2, 0, 0 ])
  end

  it "scores lost start precision as 1, 1, 1" do
    predicted = [ pub.merge("start_date" => "2026-11"), sam ]
    result = described_class.call(expected: expected, predicted: predicted)

    expect([ result.tp, result.fp, result.fn ]).to eq([ 1, 1, 1 ])
  end

  it "scores a wrong status as 1, 1, 1" do
    predicted = [ pub, sam.merge("status" => "occurred") ]
    result = described_class.call(expected: expected, predicted: predicted)

    expect([ result.tp, result.fp, result.fn ]).to eq([ 1, 1, 1 ])
  end

  it "scores unparseable output as 0, 0, 2 with blank precision and f1" do
    result = described_class.call(expected: expected, raw: "sorry, I can't")

    expect([ result.tp, result.fp, result.fn ]).to eq([ 0, 0, 2 ])
    expect(result.precision).to be_nil
    expect(result.f1).to be_nil
  end

  it "scores a closed open end as 1, 1, 1" do
    predicted = [ pub, sam.merge("end_date" => "2026-11-27") ]
    result = described_class.call(expected: expected, predicted: predicted)

    expect([ result.tp, result.fp, result.fn ]).to eq([ 1, 1, 1 ])
  end

  it "scores a dropped bad-date event as 1, 1, 1" do
    predicted = [ pub.merge("start_date" => "2026-13-28"), sam ]
    result = described_class.call(expected: expected, predicted: predicted)

    expect([ result.tp, result.fp, result.fn ]).to eq([ 1, 1, 1 ])
  end
end
