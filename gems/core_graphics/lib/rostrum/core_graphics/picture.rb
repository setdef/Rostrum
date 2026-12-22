# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module CoreGraphics
    class Picture
      def initialize(canvas, image)
        @canvas = canvas
        @image = image
        @step = canvas.step
      end

      def draw = @canvas.upright(@image.x, bottom) { @canvas.draw_image(area, decoded) }

      private def bottom = @image.y + @image.height

      private def area = Rostrum::Rect.new(0.0, 0.0, @image.width, @image.height)

      private def decoded = @step.CGImageSourceCreateImageAtIndex(@step.CGImageSourceCreateWithData(data, nil), 0, nil)

      private def data = @image.png.then { @step.const_get(:NSData).data_with_bytes(it, length: it.bytesize) }
    end
  end
end
