# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

module Asobi
  module FontTags
    class Tags < Data.define(:options)
      def put = options.except(:weight, :spacing).merge(font:)

      def font = names.empty? ? family : tagged

      def tagged = [*names, family || Drawing::FONT].join(", ")

      def family = options[:font]

      def names = [spacing, weight].compact

      private def spacing = options[:spacing]&.then { "asobi-spacing-#{Asobi.fmt(Check.number(it, word: :text, name: :spacing, example: SPACED))}" }

      private def weight = options[:weight]&.then { "asobi-weight-#{FontTags.weight(it)}" }
    end
  end
end
