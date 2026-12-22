# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Painter
      def initialize(pen, studio, look = Rostrum::Look::AROUND)
        @pen = pen
        @studio = studio
        @look = look
      end

      def rect(rect) = shape(Polygons.corners(rect))

      def path(path) = Polygons.of(path).each { shape(it) }

      def words(words) = Words.new(@pen, @studio.typeface.face(words.font), words).write(@look)

      def image(image)
        @pen.ink(Rostrum::Color.new(red: 255, green: 255, blue: 255))
        @studio.pictures.plate(image).draw(@pen.graphics)
      end

      def placed(placed) = @pen.under(placed.matrix) { placed.picture.draw(self) }

      def styled(styled) = within(styled)

      def group(group) = within(group)

      private def within(arrangement)
        look = arrangement.look
        Layer.new(@pen, look).around { draw(arrangement.pictures, inside(look)) }
      end

      private def inside(look) = Painter.new(@pen, @studio, look.inside(@look))

      private def draw(pictures, painter) = pictures.each { it.draw(painter) }

      private def shape(points) = Brush.new(@pen, @look).paint(points)
    end
  end
end
