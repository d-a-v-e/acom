# frozen_string_literal: true

require "json"

module Eval
  class Prediction
    Result = Data.define(:events, :dropped, :fence_counter)

    def self.parse(raw)
      new(raw).parse
    end

    def self.from_events(events)
      new(nil).from_events(events)
    end

    def initialize(raw)
      @raw = raw
    end

    def parse
      text, fence_counter = unwrap(@raw.to_s)
      parsed = JSON.parse(text)
      events = parsed.is_a?(Hash) ? parsed["events"] : nil
      unless events.is_a?(Array)
        return Result.new(events: [], dropped: 0, fence_counter: fence_counter)
      end

      result = from_events(events)
      Result.new(events: result.events, dropped: result.dropped, fence_counter: fence_counter)
    rescue JSON::ParserError
      Result.new(events: [], dropped: 0, fence_counter: fence_counter || 0)
    end

    def from_events(events)
      kept = []
      dropped = 0

      Array(events).each do |event|
        if valid_event?(event)
          kept << event
        else
          dropped += 1
        end
      end

      Result.new(events: kept, dropped: dropped, fence_counter: 0)
    end

    private

    def unwrap(text)
      stripped = text.strip
      return [ text, 0 ] unless stripped.start_with?("```")

      inner = stripped.sub(/\A```(?:json)?\s*/, "").sub(/\s*```\z/, "")
      [ inner, 1 ]
    end

    def valid_event?(event)
      PartialDates.new(field(event, "start_date"))
      PartialDates.new(field(event, "end_date"))
      true
    rescue PartialDates::InvalidDate
      false
    end

    def field(event, key)
      event[key] || event[key.to_sym]
    end
  end
end
