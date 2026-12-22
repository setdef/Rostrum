# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module CoreGraphics
    class Face < Data.define(:font, :metrics)
      def self.of(step, font) = new(font, Rostrum::Metrics.new(ascent: step.CTFontGetAscent(font), descent: step.CTFontGetDescent(font), cap_height: step.CTFontGetCapHeight(font)))

      # Rostrum puts the middle of words at their baseline less half the difference of their rounded lines. A
      # baseline at 0 gives that offset negated, in pixels, which is scaled back to units.
      def middle(scale) = -scaled(scale).middle(0.0) / scale

      private def scaled(scale) = metrics.with(ascent: grown(:ascent, scale), descent: grown(:descent, scale))

      private def grown(line, scale) = metrics.public_send(line) * scale
    end
  end
end
