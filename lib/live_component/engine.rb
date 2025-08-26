require "live_component"

module LiveComponent
  class Engine < ::Rails::Engine
    isolate_namespace LiveComponent

    initializer "live-component.include_helpers" do
      ActiveSupport.on_load(:action_controller) do
        include LiveComponent::ApplicationHelper
      end
    end
  end
end
