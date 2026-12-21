# frozen_string_literal: true

module DraftsHelper
  def draft_heading(draft)
    name = draft.submitter_name.presence || "Untitled"
    "#{name} · #{draft.written_on}"
  end
end
