# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Mask
      def initialize(pen) = @pen = pen

      def rect(rect) = @pen.fill(Polygons.corners(rect))

      def path(path) = Polygons.of(path).each { @pen.fill(it) }

      def words(_words) = nil

      def image(image) = @pen.fill(Polygons.corners(image))

      def placed(placed) = @pen.under(placed.matrix) { placed.picture.draw(self) }

      def styled(styled) = styled.picture.draw(self)

      def group(group) = group.pictures.each { it.draw(self) }
    end
  end
end
