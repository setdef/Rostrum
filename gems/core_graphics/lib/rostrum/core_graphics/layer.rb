# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module CoreGraphics
    class Layer
      def initialize(canvas, look)
        @canvas = canvas
        @look = look
      end

      def around(&) = @look.layer? ? @canvas.inside { layer(&) } : yield

      def shadow(shadow) = Umbra.new(@canvas, shadow).cast

      def clip(clip)
        @canvas.begin_path
        clip.window.draw(Outline.new(@canvas))
        @canvas.clip
      end

      private def layer(&)
        @look.effects.each { it.apply(self) }
        @canvas.transparent(@look.opacity || 1.0, &)
      end
    end
  end
end
