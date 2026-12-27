# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Drafts", type: :request do
  let(:auth_headers) do
    {
      "HTTP_AUTHORIZATION" => ActionController::HttpAuthentication::Basic.encode_credentials("family", "secret")
    }
  end

  let(:valid_params) do
    {
      draft: {
        submitter_name: "Sam",
        written_on: "2026-11-27",
        body: "Went to the pub.",
        events: [
          { summary: "Went to the pub", start_date: "2026-11-27", end_date: "2026-11-27", status: "occurred" }
        ]
      }
    }
  end

  around do |example|
    previous_user = ENV["ACOM_BASIC_AUTH_USER"]
    previous_password = ENV["ACOM_BASIC_AUTH_PASSWORD"]
    previous_author = ENV["ACOM_AUTHOR_NAME"]
    ENV["ACOM_BASIC_AUTH_USER"] = "family"
    ENV["ACOM_BASIC_AUTH_PASSWORD"] = "secret"
    ENV["ACOM_AUTHOR_NAME"] = "David"
    example.run
  ensure
    ENV["ACOM_BASIC_AUTH_USER"] = previous_user
    ENV["ACOM_BASIC_AUTH_PASSWORD"] = previous_password
    ENV["ACOM_AUTHOR_NAME"] = previous_author
  end

  it "requires basic auth" do
    get drafts_path
    expect(response).to have_http_status(:unauthorized)
  end

  it "requires basic auth to export drafts" do
    get export_drafts_path
    expect(response).to have_http_status(:unauthorized)
  end

  it "exports drafts with a body and omits submitter names" do
    david = Draft.create!(valid_params[:draft].merge(submitter_name: "David"))
    other = Draft.create!(valid_params[:draft].merge(submitter_name: "Sam", body: "Saw an old friend."))
    blank = Draft.create!(valid_params[:draft].merge(submitter_name: "Sam", body: nil))

    get export_drafts_path, headers: auth_headers

    expect(response).to have_http_status(:ok)
    expect(response.media_type).to eq("text/yaml")
    expect(response.body).not_to include("submitter_name")
    expect(response.body).not_to include("David")
    expect(response.body).not_to include("Sam")
    expect(response.headers["X-Skipped-Draft-Ids"]).to eq(blank.id.to_s)

    entries = YAML.safe_load(response.body, permitted_classes: [ Date ], aliases: true)
    expect(entries.map { |entry| entry["id"] }).to eq([ "draft_#{david.id}", "draft_#{other.id}" ])
    expect(entries.first["origin"]).to eq("david")
    expect(entries.second["origin"]).to eq("other")
    expect(entries.first["body"]).to eq("Went to the pub.")
    expect(entries.first.dig("expected", "events").first["summary"]).to eq("Went to the pub")
  end

  it "saves a submitted draft" do
    expect {
      post drafts_path, params: valid_params, headers: auth_headers
    }.to change(Draft, :count).by(1)

    expect(response).to redirect_to(drafts_path)
    expect(Draft.last.events.first["summary"]).to eq("Went to the pub")
  end

  it "updates a draft" do
    draft = Draft.create!(valid_params[:draft])

    patch draft_path(draft), params: valid_params.deep_merge(draft: { body: "Updated body." }), headers: auth_headers

    expect(response).to redirect_to(drafts_path)
    expect(draft.reload.body).to eq("Updated body.")
  end

  it "fills the body from Claude without saving" do
    allow(DraftBody).to receive(:available?).and_return(true)
    allow(DraftBody).to receive(:new).and_return(instance_double(DraftBody, call: "Generated journal text."))

    expect {
      post generate_drafts_path, params: valid_params, headers: auth_headers
    }.not_to change(Draft, :count)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Generated journal text.")
  end

  it "replaces the form when Turbo asks for a stream" do
    allow(DraftBody).to receive(:available?).and_return(true)
    allow(DraftBody).to receive(:new).and_return(instance_double(DraftBody, call: "Generated journal text."))

    post generate_drafts_path,
         params: valid_params,
         headers: auth_headers.merge("Accept" => "text/vnd.turbo-stream.html")

    expect(response).to have_http_status(:ok)
    expect(response.media_type).to eq("text/vnd.turbo-stream.html")
    expect(response.body).to include("Generated journal text.")
    expect(response.body).to include("draft_form")
  end
end
