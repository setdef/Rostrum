# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Brush
      def initialize(pen, look)
        @pen = pen
        @look = look
      end

      def paint(points)
        fill(points) if @look.fills?
        stroke(points) if @look.strokes?
      end

      private def fill(points)
        color = @look.fill #: Rostrum::Color
        @pen.ink(color)
        @pen.fill(points)
      end

      private def stroke(points)
        color = @look.stroke #: Rostrum::Color
        width = @look.stroke_width #: Float
        @pen.ink(color)
        @pen.outline(points, width)
      end
    end
  end
end
