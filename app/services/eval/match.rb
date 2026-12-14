# frozen_string_literal: true

module Eval
  class Match
    def self.hit?(predicted, expected)
      new(predicted, expected).hit?
    end

    def initialize(predicted, expected)
      @predicted = predicted
      @expected = expected
    end

    def hit?
      date_equal?(field(@predicted, "start_date"), field(@expected, "start_date")) &&
        date_equal?(field(@predicted, "end_date"), field(@expected, "end_date")) &&
        field(@predicted, "status").to_s == field(@expected, "status").to_s
    end

    private

    def field(event, key)
      event[key] || event[key.to_sym]
    end

    def date_equal?(left, right)
      PartialDates.new(left) == PartialDates.new(right)
    end
  end
end
