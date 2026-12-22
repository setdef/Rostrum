# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Pen
      DEPTH = [0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0].freeze

      def self.rows(matrix)
        across_x, across_y, down_x, down_y, right, down = matrix.to_a
        [across_x, down_x, 0.0, right, across_y, down_y, 0.0, down, *DEPTH]
      end

      attr_reader :graphics

      def initialize(lota)
        @graphics = lota.const_get(:Graphics)
        @math = lota.const_get(:Math)
        @ink = Ink.new(1.0, nil)
        @stencil = nil
      end

      def faded(opacity, &) = inked(@ink.with(alpha: @ink.alpha * opacity), &)

      def tinted(color, &) = inked(@ink.with(tint: color), &)

      def ink(color) = @graphics.color = @ink.of(color)

      def fill(points) = @math.triangulate(points).each { @graphics.polygon(:fill, it) }

      def outline(points, width)
        @graphics.line_width = width
        @graphics.polygon(:line, points)
      end

      def under(matrix)
        @graphics.push
        @graphics.apply_transform(transform(matrix))
        yield
      ensure
        @graphics.pop
      end

      def stencil(mode) = @graphics.stencil_mode = @stencil = mode

      def stencilled
        yield
      ensure
        stencil(nil) if @stencil
      end

      private def transform(matrix)
        transform = @math.const_get(:Transform).new
        transform.matrix = Pen.rows(matrix)
        transform
      end

      private def inked(ink)
        was = @ink
        @ink = ink
        yield
      ensure
        @ink = was
      end
    end
  end
end
