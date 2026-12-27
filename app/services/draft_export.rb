# frozen_string_literal: true

# Serialises drafts that have a body into eval fixture hashes.
# Names stay on the server; origin is the only writer mark that leaves.
class DraftExport
  Error = Class.new(StandardError)

  def initialize(author_name: ENV["ACOM_AUTHOR_NAME"])
    @author_name = author_name.to_s.strip
  end

  def call
    raise Error, "ACOM_AUTHOR_NAME must be set" if refuse_blank_author_name?

    skipped_ids = []
    entries = []

    Draft.order(:id).find_each do |draft|
      if draft.body.blank?
        skipped_ids << draft.id
        next
      end

      entries << serialize(draft)
    end

    { entries: entries, skipped_ids: skipped_ids }
  end

  private

  def refuse_blank_author_name?
    @author_name.blank? && Rails.env.production?
  end

  def serialize(draft)
    {
      "id" => "draft_#{draft.id}",
      "written_on" => draft.written_on.iso8601,
      "source" => draft.source,
      "origin" => origin_for(draft.submitter_name),
      "body" => draft.body,
      "expected" => { "events" => draft.events }
    }
  end

  def origin_for(submitter_name)
    return "other" if @author_name.blank?

    submitter_name.to_s.strip.downcase == @author_name.downcase ? "david" : "other"
  end
end
