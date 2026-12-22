# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Camera
      def initialize(lota:, fonts:)
        @lota = lota
        @typeface = Typeface.new(lota, fonts)
      end

      def shoot(stage, pictures)
        sheet = Sheet.new(@lota, stage, @typeface)
        pictures.each { yield sheet.shot(it) }
      end

      def metrics(font) = @typeface.face(font).metrics

      def width(text, font) = @typeface.face(font).width(text)
    end
  end
end
