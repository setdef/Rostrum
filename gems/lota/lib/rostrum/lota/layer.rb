# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Layer
      def initialize(pen, look)
        @pen = pen
        @look = look
        @shadows = []
      end

      def around(&) = @pen.stencilled { passes(&) }

      def shadow(shadow) = @shadows << shadow

      def clip(clip)
        @pen.stencil(:draw)
        clip.window.draw(Mask.new(@pen))
        @pen.stencil(:test)
      end

      private def passes(&)
        prepare
        @shadows.each { cast(it, &) }
        layer(&)
      end

      private def prepare = @look.effects.each { it.apply(self) }

      private def cast(shadow, &) = @pen.under(Layer.offset(shadow)) { @pen.tinted(Layer.shade(shadow)) { layer(&) } }

      private def layer(&) = @pen.faded(@look.opacity || 1.0, &)

      def self.offset(shadow) = Rostrum::Matrix.translation(shadow.right, shadow.down)

      def self.shade(shadow) = shadow.color.faded(shadow.opacity)
    end
  end
end
