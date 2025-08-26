# frozen_string_literal: true

module LiveComponent
  class StateBuilder
    class << self
      def build(definition)
        klass = definition["ruby_class"]
        args = definition["args"] || []
        kwargs = definition["kwargs"] || {}
        slots = build_slots(definition.fetch("slots", {})) || {}

        State.new(
          klass: klass,
          args: args,
          kwargs: kwargs,
          slots: slots,
          content: definition["content"]
        )
      end

      private

      def build_slots(slot_map)
        return unless slot_map

        {}.tap do |results|
          slot_map.each do |slot_name, slot_entries|
            results[slot_name] = slot_entries.map do |slot_entry|
              StateBuilder.build(slot_entry)
            end
          end
        end
      end
    end
  end
end
