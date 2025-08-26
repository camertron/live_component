# frozen_string_literal: true

module LiveComponent
  class State
    attr_reader :root, :klass, :args, :kwargs, :slots, :subs
    attr_accessor :content

    alias root? root

    def initialize(root: false, klass: nil, args: [], kwargs: {}, slots: {}, subs: {}, content: nil)
      @root = root
      @klass = klass
      @args = args
      @kwargs = kwargs
      @slots = slots
      @subs = subs
      @content = content
    end

    def root!
      @root = true
    end

    def to_h
      {
        ruby_class: @klass,
        args: @args,
        kwargs: @kwargs,

        slots: @slots.each_with_object({}) do |(k, v), h|
          h[k] = v.map(&:to_h)
        end,

        subs: @subs.each_with_object({}) do |(k, v), h|
          h[k] = v.to_h
        end,

        content: @content,
      }
    end

    def to_json
      to_h.to_json
    end
  end
end
