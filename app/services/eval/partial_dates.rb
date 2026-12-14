# frozen_string_literal: true

module Eval
  class PartialDates
    InvalidDate = Class.new(StandardError)

    attr_reader :date, :precision

    def initialize(value)
      if value.nil?
        @date = nil
        @precision = nil
        @open_ended = true
        return
      end

      @open_ended = false

      if value.is_a?(Date)
        @date = value
        @precision = :day
        return
      end

      raise InvalidDate, "Invalid date" unless value.is_a?(String)

      parse_string(value)
    end

    def open_ended?
      @open_ended
    end

    def ==(other)
      other.is_a?(PartialDates) &&
        open_ended? == other.open_ended? &&
        date == other.date &&
        precision == other.precision
    end

    private

    def parse_string(value)
      case value
      when /\A(\d{4})-(\d{2})-(\d{2})\z/
        @precision = :day
        @date = build_date(Regexp.last_match(1), Regexp.last_match(2), Regexp.last_match(3))
      when /\A(\d{4})-(\d{2})\z/
        @precision = :month
        @date = build_date(Regexp.last_match(1), Regexp.last_match(2), 1)
      when /\A(\d{4})\z/
        @precision = :year
        @date = build_date(Regexp.last_match(1), 1, 1)
      else
        raise InvalidDate, "Invalid date"
      end
    end

    def build_date(year, month, day)
      Date.new(year.to_i, month.to_i, day.to_i)
    rescue Date::Error
      raise InvalidDate, "Invalid date"
    end
  end
end
