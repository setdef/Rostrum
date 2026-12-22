# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Pictures
      def initialize(lota)
        @image = lota.const_get(:Graphics).const_get(:Image)
        @filesystem = lota.const_get(:Filesystem)
        @decoded = {}
      end

      def plate(image) = Plate.new(self[image.png], image)

      def [](png) = @decoded[png] ||= @image.new(@filesystem.new_file_data(png, "image.png").first)
    end

    class Plate < Data.define(:picture, :image)
      def draw(graphics) = graphics.draw(picture, *place)

      def place = [image.x, image.y, 0.0, across, down]

      def across = image.width / picture.width

      def down = image.height / picture.height
    end
  end
end
