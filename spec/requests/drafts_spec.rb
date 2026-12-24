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
    ENV["ACOM_BASIC_AUTH_USER"] = "family"
    ENV["ACOM_BASIC_AUTH_PASSWORD"] = "secret"
    example.run
  ensure
    ENV["ACOM_BASIC_AUTH_USER"] = previous_user
    ENV["ACOM_BASIC_AUTH_PASSWORD"] = previous_password
  end

  it "requires basic auth" do
    get drafts_path
    expect(response).to have_http_status(:unauthorized)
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
