# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Polygons
      STEPS = 16

      def self.corners(shape)
        left = shape.x
        top = shape.y
        right = left + shape.width
        bottom = top + shape.height
        [left, top, right, top, right, bottom, left, bottom]
      end

      def self.of(path) = new(path.commands).to_a

      def initialize(commands)
        @outlines = []
        commands.each { public_send(it.first, it) }
      end

      def to_a = @outlines.reject { it.size < 6 }

      def move(command) = @outlines << Polygons.point(command)

      def line(command) = @outlines.last.concat(Polygons.point(command))

      def self.point(command) = command.drop(1) #: Array[Float]

      def cubic(command) = @outlines.last.concat(curve(command))

      def close(_command) = nil

      private def curve(command)
        controls = command.drop(1) #: Array[Float]
        Curve.new(@outlines.last.last(2), controls).points
      end
    end
  end
end
