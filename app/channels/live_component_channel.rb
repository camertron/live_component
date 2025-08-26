# frozen_string_literal: true

require "json"

class LiveComponentChannel < ApplicationCable::Channel
  def subscribed
    stream_from "live_component"
  end

  def receive(data)
    state = JSON.parse(data["payload"])
    request_id = data["request_id"]

    result = LiveComponent::RenderController.renderer.render(
      :show, assigns: { state: state }, layout: false
    )

    ActionCable.server.broadcast(
      "live_component",
      { payload: result, request_id: request_id }
    )
  end
end
