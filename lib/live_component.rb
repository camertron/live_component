# frozen_string_literal: true

module LiveComponent
  autoload :Base,         "live_component/base"
  autoload :StateBuilder, "live_component/state_builder"
  autoload :TagBuilder,   "live_component/tag_builder"
  autoload :State,        "live_component/state"
  autoload :Utils,        "live_component/utils"
end

if defined?(Rails)
  require "live_component/engine"
end
