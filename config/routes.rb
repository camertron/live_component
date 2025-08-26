# frozen_string_literal: true

LiveComponent::Engine.routes.draw do
  get "/render", to: "render#show", as: "render"
  get "/render/:id", to: "render#show", as: "render_id"
end
