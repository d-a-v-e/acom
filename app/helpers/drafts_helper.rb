# frozen_string_literal: true

module DraftsHelper
  STATUS_LABELS = {
    "occurred" => "Happened",
    "planned" => "Planned",
    "ongoing" => "Still going"
  }.freeze

  def draft_heading(draft)
    name = draft.submitter_name.presence || "Untitled"
    "#{name} · #{draft.written_on}"
  end

  def status_label(status)
    STATUS_LABELS.fetch(status, status)
  end
end
