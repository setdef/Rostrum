# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module CoreGraphics
    class Painter
      def initialize(canvas, type, look = Rostrum::Look::AROUND)
        @canvas = canvas
        @type = type
        @look = look
      end

      def rect(rect) = shape(:nonzero) { it.rect(rect) }

      def path(path) = shape(path.fill_rule) { it.path(path) }

      def words(words) = Line.new(@type, words, @canvas).write(@look)

      def image(image) = Picture.new(@canvas, image).draw

      def placed(placed) = @canvas.under(placed.matrix) { placed.picture.draw(self) }

      def styled(styled) = within(styled)

      def group(group) = within(group)

      private def within(arrangement)
        look = arrangement.look
        Layer.new(@canvas, look).around { draw(arrangement.pictures, look.inside(@look)) }
      end

      private def draw(pictures, look) = Painter.new(@canvas, @type, look).then { |painter| pictures.each { it.draw(painter) } }

      private def shape(rule)
        @canvas.begin_path
        yield Outline.new(@canvas)
        Brush.new(@canvas, @look).paint(rule)
      end
    end
  end
end
