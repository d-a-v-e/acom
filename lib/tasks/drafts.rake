# frozen_string_literal: true

namespace :drafts do
  desc "Pull labelled drafts from the live app into spec/fixtures/evals/entries"
  task pull: :environment do
    result = DraftPull.new.call

    puts "wrote: #{result.fetch(:written).join(", ").presence || "(none)"}"
    puts "pruned: #{result.fetch(:pruned).join(", ").presence || "(none)"}"
    skipped = result.fetch(:skipped_ids)
    puts "skipped (no body): #{skipped.join(", ")}" if skipped.any?
  rescue DraftPull::Error => e
    abort e.message
  end
end
