# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module CoreGraphics
    class Bitmap < Data.define(:step, :context, :stage)
      def self.of(step, stage) = new(step, context(step, stage.width, stage.height), stage)

      def self.context(step, width, height) = step.CGBitmapContextCreate(nil, width, height, 8, width * 4, srgb(step), step.const_get(:KCGImageAlphaPremultipliedLast))

      def self.srgb(step) = step.CGColorSpaceCreateWithName(step.const_get(:KCGColorSpaceSRGB))

      def frame = stage.frame(:rgba, pixels)

      def pixels = step.CGBitmapContextGetData(context).read_bytes(bytes)

      def bytes = stage.width * stage.height * 4
    end

    class Sheet
      def initialize(step, stage, type)
        @stage = stage
        @bitmap = Bitmap.of(step, stage)
        @canvas = Canvas.new(step, @bitmap.context)
        @painter = Painter.new(@canvas, type)
      end

      def shot(picture)
        @canvas.upright(0.0, @stage.height.to_f) { Rostrum::Group.new(pictures: [@stage.backdrop, picture]).draw(@painter) }
        @bitmap.frame
      end
    end
  end
end
