# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module CoreGraphics
    class Umbra
      def initialize(canvas, shadow)
        @canvas = canvas
        @shadow = shadow
        @scale = canvas.scale
      end

      def cast = @canvas.shadow(offset, @shadow.blur * 2 * @scale, color)

      private def offset = @canvas.step.const_get(:CGSize)[right, -down]

      private def right = @shadow.right * @scale

      private def down = @shadow.down * @scale

      private def color = shade.fractions.then { |red, green, blue, alpha| @canvas.step.CGColorCreateSRGB(red, green, blue, alpha) }

      private def shade = @shadow.color.faded(@shadow.opacity)
    end
  end
end
