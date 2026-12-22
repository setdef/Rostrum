# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Words
      RING = (0...16).map { [Math.cos(it * Math::PI / 8), Math.sin(it * Math::PI / 8)] }.freeze #: Array[[Float, Float]]

      def self.ring(look)
        width = look.stroke_width #: Float
        RING.map { |across, down| [across * width / 2.0, down * width / 2.0] }
      end

      def initialize(pen, face, words)
        @pen = pen
        @face = face
        @words = words
      end

      def write(look)
        outline(look) if look.strokes?
        fill(look) if look.fills?
      end

      private def outline(look)
        color = look.stroke #: Rostrum::Color
        @pen.ink(color)
        Words.ring(look).each { |right, down| letters(right, down) }
      end

      private def fill(look)
        color = look.fill #: Rostrum::Color
        @pen.ink(color)
        letters(0.0, 0.0)
      end

      private def letters(right, down) = @face.write(@pen.graphics, @words.text, point(right, down))

      private def point(right, down) = [left + right, top + down]

      private def left = @words.x - (@face.width(@words.text) / 2.0)

      private def top = @words.y - @face.rise
    end
  end
end
