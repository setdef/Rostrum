# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module CoreGraphics
    class Camera
      FRAMEWORKS = %w[CoreGraphics CoreText ImageIO].freeze

      def initialize(step:)
        @step = step
        @type = Type.new(step)
        FRAMEWORKS.each { step.framework(it) }
      end

      def metrics(font) = @type.metrics(font)

      def width(text, font) = @type.advance(text, font)

      def shoot(stage, pictures)
        sheet = Sheet.new(@step, stage, @type)
        pictures.each { yield sheet.shot(it) }
      end
    end
  end
end
