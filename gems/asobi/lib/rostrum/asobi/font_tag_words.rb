# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

module Asobi
  module FontTags
    class Words < Data.define(:string, :size, :font, :origin, :x, :y)
      def centered? = origin == :center

      def svg = yield(untagged).sub("<text ", "<text #{attributes}")

      def untagged = with(font: font.gsub(TAG, ""))

      def attributes = tags.map { |tag, value| FontTags.attribute(tag, value) }.join

      def tags = font.scan(TAG).reverse #: Array[[String, String]]
    end
  end
end
