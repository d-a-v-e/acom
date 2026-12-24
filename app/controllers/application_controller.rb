require "digest"

class ApplicationController < ActionController::Base
  # Family will use a mix of phones; do not require the newest browsers.
  # allow_browser versions: :modern

  before_action :authenticate_family

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  private

  def authenticate_family
    username = ENV["ACOM_BASIC_AUTH_USER"].to_s
    password = ENV["ACOM_BASIC_AUTH_PASSWORD"].to_s

    if username.blank? || password.blank?
      raise "ACOM_BASIC_AUTH_USER and ACOM_BASIC_AUTH_PASSWORD must be set" if Rails.env.production?

      return
    end

    authenticate_or_request_with_http_basic("ACOM") do |given_user, given_password|
      secure_match?(given_user, username) & secure_match?(given_password, password)
    end
  end

  def secure_match?(given, expected)
    ActiveSupport::SecurityUtils.secure_compare(
      Digest::SHA256.hexdigest(given.to_s),
      Digest::SHA256.hexdigest(expected.to_s)
    )
  end
end
