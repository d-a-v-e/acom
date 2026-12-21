# frozen_string_literal: true

class Draft < ApplicationRecord
  STATUSES = %w[occurred planned ongoing].freeze
  DATE_FORMAT = /\A\d{4}(?:-\d{2}(?:-\d{2})?)?\z/

  validates :submitter_name, :written_on, presence: true
  validate :events_are_well_formed

  def events
    super.presence || []
  end

  def events=(value)
    super(normalize_events(value))
  end

  private

  def normalize_events(value)
    Array(value).filter_map do |event|
      event = event.to_unsafe_h if event.respond_to?(:to_unsafe_h)
      event = event.stringify_keys
      next if event.values_at("summary", "start_date", "end_date", "status").all?(&:blank?)

      {
        "summary" => event["summary"].to_s.strip,
        "start_date" => event["start_date"].to_s.strip,
        "end_date" => event["end_date"].to_s.strip.presence,
        "status" => event["status"].to_s.strip
      }
    end
  end

  def events_are_well_formed
    if events.empty?
      errors.add(:events, "need at least one event")
      return
    end

    events.each_with_index do |event, index|
      label = "event #{index + 1}"
      errors.add(:events, "#{label} needs a summary") if event["summary"].blank?
      errors.add(:events, "#{label} needs a start date") if event["start_date"].blank?
      errors.add(:events, "#{label} start date must be YYYY, YYYY-MM or YYYY-MM-DD") if event["start_date"].present? && event["start_date"] !~ DATE_FORMAT
      if event["end_date"].present? && event["end_date"] !~ DATE_FORMAT
        errors.add(:events, "#{label} end date must be YYYY, YYYY-MM or YYYY-MM-DD")
      end
      errors.add(:events, "#{label} needs a status") unless STATUSES.include?(event["status"])
      if event["status"] == "ongoing" && event["end_date"].present?
        errors.add(:events, "#{label} is ongoing, so end date must be blank")
      end
      if event["status"] != "ongoing" && event["status"].present? && event["end_date"].blank?
        errors.add(:events, "#{label} needs an end date unless it is ongoing")
      end
    end
  end
end
