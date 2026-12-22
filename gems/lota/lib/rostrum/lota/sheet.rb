# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Studio < Data.define(:typeface, :pictures)
      def self.of(lota, typeface) = new(typeface, Pictures.new(lota))
    end

    class Sheet
      def self.canvas(graphics, stage) = graphics.const_get(:Canvas).new(stage.width, stage.height, msaa: 8)

      def initialize(lota, stage, typeface)
        @graphics = lota.const_get(:Graphics)
        @stage = stage
        @canvas = Sheet.canvas(@graphics, stage)
        @painter = Painter.new(Pen.new(lota), Studio.of(lota, typeface))
      end

      def shot(picture)
        drawing { Rostrum::Group.new(pictures: [@stage.backdrop, picture]).draw(@painter) }
        @stage.frame(:rgba, @graphics.readback_texture(@canvas).string)
      end

      private def drawing
        @graphics.push(:all)
        @graphics.set_canvas(@canvas, depthstencil: true)
        yield
      ensure
        @graphics.pop
      end
    end
  end
end
