# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Face
      def initialize(typeface, font)
        @typeface = typeface
        @font = font
        @lota = typeface.font(font)
        @spacing = font.spacing
      end

      attr_reader :lota

      def width(text) = @lota.width(text) + (@spacing * text.size)

      def metrics = @metrics ||= Rostrum::Metrics.new(ascent: @lota.ascent.to_f, descent: -@lota.descent.to_f, cap_height: capital_height)

      def rise = (@lota.ascent - @lota.descent) / 2.0

      def write(graphics, text, point)
        left, top = point
        letters(text, left).each { |letters, at| graphics.print(letters, @lota, at, top) }
      end

      private def capital_height = capital.bearing.last / @lota.dpi_scale

      private def capital = @typeface.rasterizer(@font, @lota).glyph_data("H")

      private def letters(text, left) = @spacing.zero? ? [[text, left]] : spaced(text, left)

      private def spaced(text, left)
        text.chars.map do |letter|
          pair = [letter, left] #: [String, Float]
          left += width(letter)
          pair
        end
      end
    end
  end
end
