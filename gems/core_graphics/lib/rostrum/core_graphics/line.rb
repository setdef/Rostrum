# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module CoreGraphics
    class Line
      def initialize(type, words, canvas)
        @type = type
        @words = words
        @canvas = canvas
        @line = nil
      end

      def write(look) = @canvas.upright(left, baseline) { type(Brush.new(@canvas, look).text) }

      private def type(mode)
        return unless mode

        @canvas.text_mode(mode)
        @canvas.text_home
        @type.step.CTLineDraw(line, @canvas.context)
      end

      private def line = @line ||= @type.line(@words)

      private def left = @words.x - (@type.width(line) / 2.0)

      private def baseline = @words.y + @type.middle(@words.font, @canvas.scale)
    end
  end
end
