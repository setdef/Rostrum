# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module CoreGraphics
    class Brush
      PATHS = {
        [true, false, :nonzero] => 0,
        [true, false, :evenodd] => 1,
        [false, true, :nonzero] => 2,
        [false, true, :evenodd] => 2,
        [true, true, :nonzero] => 3,
        [true, true, :evenodd] => 4,
      }.freeze
      TEXT = { [true, false] => 0, [false, true] => 1, [true, true] => 2 }.freeze

      def initialize(canvas, look)
        @canvas = canvas
        @look = look
      end

      def paint(rule) = PATHS[[@look.fills?, @look.strokes?, rule]]&.then { |mode| ink && @canvas.draw_path(mode) }

      def text = TEXT[[@look.fills?, @look.strokes?]]&.then { |mode| ink && mode }

      private def ink
        fill if @look.fills?
        stroke if @look.strokes?
        true
      end

      private def fill
        color = @look.fill #: Rostrum::Color
        @canvas.color(:fill, color)
      end

      private def stroke
        color = @look.stroke #: Rostrum::Color
        @canvas.color(:stroke, color)
        width = @look.stroke_width #: Float
        @canvas.line_width(width)
      end
    end
  end
end
