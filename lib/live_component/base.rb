# frozen_string_literal: true

require "use_context"

module LiveComponent
  module Base
    SIDECAR_EXTENSIONS = %w(js ts jsx tsx).freeze

    def self.included(base)
      base.prepend(Overrides)
      base.include(InstanceMethods)
      base.extend(ClassMethods)
    end

    module ClassMethods
      def __lc_js_sidecar_files
        @__lc_js_sidecar_files ||= sidecar_files(SIDECAR_EXTENSIONS)
      end
    end

    module InstanceMethods
      include UseContext::ContextMethods

      def __lc_id
        @__lc_id ||= @__lc_attributes["data-id"] || SecureRandom.uuid
      end

      private

      def __lc_compile_if_necessary!
        return if @__lc_compiled

        if self.class.registered_slots.empty?
          @__lc_compiled = true
          return
        end

        self.class.registered_slots.each do |slot_name, slot_config|
          is_collection = self.class.slot_type(slot_name) == :collection
          singular_name = is_collection ? ActiveSupport::Inflector.singularize(slot_name) : slot_name

          __lc_slot_mod.class_eval <<~RUBY, __FILE__, __LINE__ + 1
            def with_#{singular_name}(*args, **kwargs, &block)
              new_slot_data = {}
              new_slot_data[:args] = args unless args.empty?
              new_slot_data[:kwargs] = kwargs unless kwargs.empty?

              @__lc[:slots] ||= {}
              @__lc[:slots][#{singular_name.inspect}] ||= []
              @__lc[:slots][#{singular_name.inspect}] << new_slot_data

              singular_name = #{singular_name.inspect}
              slot_def = self.class.registered_slots[#{slot_name.inspect}]

              provide_context(:__lc_context, { slot_name: singular_name, slot_def: slot_def }) do
                if block
                  super(*args, **kwargs) do |*block_args, **block_kwargs|
                    slot = block.call(*block_args, **block_kwargs)

                    if slot.is_a?(ViewComponent::Slot)
                      content = slot.instance_variable_get(:@__vc_content)
                      new_slot_data[:content] = Utils.normalize_html_whitespace(content) if content
                    end

                    slot
                  end
                else
                  super
                end
              end
            end
          RUBY
        end

        unless self.class < __lc_slot_mod
          self.class.prepend(__lc_slot_mod)
        end

        @__lc_compiled = true
      end

      def __lc_slot_mod
        @@__lc_slot_mod ||= Module.new
      end
    end

    module Overrides
      def initialize(*args, __lc_attributes: {}, **kwargs, &block)
        @__lc = { ruby_class: self.class.name }
        @__lc[:args] = args unless args.empty?
        @__lc[:kwargs] = kwargs unless kwargs.empty?
        @__lc_attributes = __lc_attributes

        use_context(:__lc_context, :slot_name) do |slot_name|
          @__lc_slot_name = slot_name if slot_name
        end

        __lc_compile_if_necessary!

        super(*args, **kwargs, &block)
      end

      def render_in(view_context, &block)
        current_state = State.new(
          klass: self.class.name,
          args: @__lc[:args] || [],
          kwargs: @__lc[:kwargs] || {},
          slots: @__lc[:slots] || {},
          subs: @__lc[:subs] || {},
        )

        result = use_context(:__lc_context, :state) do |parent_state|
          if !parent_state
            current_state.root!
          end

          if parent_state
            if @__lc_slot_name
              parent_state.slots[@__lc_slot_name] ||= []
              parent_state.slots[@__lc_slot_name] << current_state
            else
              parent_state.subs[__lc_id] = current_state
            end
          end

          provide_context(:__lc_context, { state: current_state }) do
            super
          end
        end

        if @__vc_content
          @__lc[:content] = Utils.normalize_html_whitespace(@__vc_content)
          current_state.content = @__lc[:content]
        end

        # If there are any sidecar js files, assume one of them defines a controller
        # named after the Ruby class. Otherwise, use the default LiveController.
        controller = self.class.__lc_js_sidecar_files.empty? ? "live" : self.class.name.dasherize.downcase

        attributes = {
          "data-id" => __lc_id,
          "data-controller" => controller,
          **@__lc_attributes,
        }

        if current_state.root?
          attributes["data-state"] = current_state.to_json
        end

        if @__lc_slot_name
          attributes["data-slot-name"] = @__lc_slot_name
        end

        content_tag("live-component", result, **attributes)
      end

      def form_with(rerender: nil, html: {}, **options, &block)
        if rerender
          html["data-rerender-id"] = rerender.__lc_id
          super(**options, html: html, &block)
        else
          super(**options, &block)
        end
      end
    end
  end
end
