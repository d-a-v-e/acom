# frozen_string_literal: true

class DraftsController < ApplicationController
  rate_limit to: 10, within: 1.minute, only: :generate

  before_action :set_draft, only: %i[edit update]

  def index
    @drafts = Draft.order(updated_at: :desc)
  end

  def export
    result = DraftExport.new.call
    response.set_header("X-Skipped-Draft-Ids", result.fetch(:skipped_ids).join(","))
    render plain: YAML.dump(result.fetch(:entries)), content_type: "text/yaml"
  rescue DraftExport::Error => e
    render plain: e.message, status: :service_unavailable
  end

  def new
    @draft = Draft.new(events: [ blank_event, blank_event, blank_event ])
  end

  def create
    @draft = Draft.new(draft_params)
    if @draft.save
      redirect_to drafts_path, notice: "Saved."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @draft.update(draft_params)
      redirect_to drafts_path, notice: "Saved."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def generate
    @draft = draft_from_generate_params
    @draft.events = [ blank_event ] if @draft.events.empty?
    unless DraftBody.available?
      flash.now[:alert] = "Body generation is not available yet."
      return render(@draft.persisted? ? :edit : :new, status: :unprocessable_entity)
    end

    @draft.body = DraftBody.new.call(written_on: @draft.written_on, events: @draft.events)
    render_generate
  rescue Llm::Claude::Error => e
    flash.now[:alert] = e.message
    render_generate status: :unprocessable_entity
  end

  private

  def set_draft
    @draft = Draft.find(params[:id])
  end

  def draft_params
    params.require(:draft).permit(:submitter_name, :written_on, :body, events: [ :summary, :start_date, :end_date, :status ])
  end

  def draft_from_generate_params
    if params[:id].present?
      draft = Draft.find(params[:id])
      draft.assign_attributes(draft_params)
      draft
    else
      Draft.new(draft_params)
    end
  end

  def blank_event
    { "summary" => "", "start_date" => "", "end_date" => "", "status" => "occurred" }
  end

  # Turbo ignores a 200 HTML response to a form POST, so replace the form in place.
  def render_generate(status: :ok)
    respond_to do |format|
      format.turbo_stream { render :generate, status: status }
      format.html { render(@draft.persisted? ? :edit : :new, status: status) }
    end
  end
end
