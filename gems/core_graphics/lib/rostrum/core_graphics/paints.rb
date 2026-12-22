# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module CoreGraphics
    module Paints
      SETTERS = { fill: :CGContextSetRGBFillColor, stroke: :CGContextSetRGBStrokeColor }.freeze #: Hash[Symbol, :CGContextSetRGBFillColor | :CGContextSetRGBStrokeColor]

      def color(paint, color)
        red, green, blue, alpha = color.fractions
        @step.public_send(SETTERS.fetch(paint), @context, red, green, blue, alpha)
      end

      def line_width(width) = @step.CGContextSetLineWidth(@context, width)

      def text_mode(mode) = @step.CGContextSetTextDrawingMode(@context, mode)

      def text_home = @step.CGContextSetTextPosition(@context, 0.0, 0.0)

      def shadow(offset, blur, color) = @step.CGContextSetShadowWithColor(@context, offset, blur, color)

      def draw_image(rect, image) = @step.CGContextDrawImage(@context, box(rect), image)
    end
  end
end
