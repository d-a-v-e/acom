# frozen_string_literal: true

Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  resources :drafts, only: %i[index new create edit update] do
    get :export, on: :collection
    post :generate, on: :collection
    post :generate, on: :member
  end

  root "drafts#index"
end
