# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module CoreGraphics
    class Outline
      def initialize(canvas) = @canvas = canvas

      def rect(rect) = @canvas.add_rect(rect)

      def path(path) = path.commands.each { @canvas.public_send(it.first, it) }

      def words(_words) = raise ArgumentError, "Core Graphics can't take the outline of words as a window"

      def image(_image) = raise ArgumentError, "Core Graphics can't take the outline of an image as a window"

      def placed(placed) = @canvas.under(placed.matrix) { placed.picture.draw(self) }

      def styled(styled) = styled.picture.draw(self)

      def group(group) = group.pictures.each { it.draw(self) }
    end
  end
end
