# frozen_string_literal: true

module LiveComponent
  module Utils
    WHITESPACE_REGEX = /[\f\n\r\t\v ]{2,}/

    def normalize_html_whitespace(str)
      str.gsub(WHITESPACE_REGEX, " ")
    end

    extend self
  end
end
