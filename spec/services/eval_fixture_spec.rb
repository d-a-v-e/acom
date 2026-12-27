# frozen_string_literal: true

require "rails_helper"

RSpec.describe EvalFixture do
  it "loads entry_001 from the eval fixtures root" do
    expect(described_class.path_for("entry_001")).to eq(
      Rails.root.join("spec/fixtures/evals/entry_001.yml")
    )
  end

  it "loads draft ids from the entries folder" do
    expect(described_class.path_for("draft_12")).to eq(
      Rails.root.join("spec/fixtures/evals/entries/draft_12.yml")
    )
  end
end
