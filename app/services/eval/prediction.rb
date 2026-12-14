# frozen_string_literal: true

require "json"

module Eval
  class Prediction
    Result = Data.define(:events, :dropped, :dropped_events, :fence_counter, :parsed)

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
        return Result.new(events: [], dropped: 0, dropped_events: [], fence_counter: fence_counter, parsed: false)
      end

      result = from_events(events)
      Result.new(
        events: result.events,
        dropped: result.dropped,
        dropped_events: result.dropped_events,
        fence_counter: fence_counter,
        parsed: true
      )
    rescue JSON::ParserError
      Result.new(events: [], dropped: 0, dropped_events: [], fence_counter: fence_counter || 0, parsed: false)
    end

    def from_events(events)
      kept = []
      dropped_events = []

      Array(events).each do |event|
        if valid_event?(event)
          kept << event
        else
          dropped_events << event
        end
      end

      Result.new(
        events: kept,
        dropped: dropped_events.size,
        dropped_events: dropped_events,
        fence_counter: 0,
        parsed: true
      )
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
