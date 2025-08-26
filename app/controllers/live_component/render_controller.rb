# frozen_string_literal: true

require "json"

module LiveComponent
  class RenderController < ApplicationController
    def show
      # if params[:id]
      #   raw_state = Rails.cache.read(params[:id])

      #   unless raw_state
      #     render plain: "Not Found", status: 404
      #     return
      #   end

      #   Rails.cache.delete(params[:id])
      #   @state = JSON.parse(raw_state)
      # end

      render layout: false
    end
  end
end
