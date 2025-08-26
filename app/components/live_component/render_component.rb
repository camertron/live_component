# frozen_string_literal: true

module LiveComponent
  class RenderComponent < ViewComponent::Base
    def initialize(state)
      @state = LiveComponent::StateBuilder.build(state)
    end

    def render_in(view_context, &block)
      component = component_klass.new(*@state.args, **@state.kwargs.symbolize_keys)
      component.render_in(view_context) do
        apply_slots(component, @state.slots)
        block.call(component) if block
        @state.content
      end
    end

    private

    def component_klass
      @component_klass ||= Object.const_get(@state.klass)
    end

    def apply_slots(component_instance, slots)
      slots.each do |slot_method, slot_defs|
        slot_defs.each do |slot_def|
          component_instance.send("with_#{slot_method}", *slot_def.args, **slot_def.kwargs) do |slot_instance|
            apply_slots(slot_instance, slot_def.slots)
            slot_def.content
          end
        end
      end
    end
  end
end
