# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module CoreGraphics
    class Fonts
      WEIGHTS = { 100 => -0.8, 200 => -0.6, 300 => -0.4, 400 => 0.0, 500 => 0.23, 600 => 0.3, 700 => 0.4, 800 => 0.56, 900 => 0.62 }.freeze

      def initialize(step)
        @step = step
        @faces = {}
      end

      def [](font) = face(font).font

      def metrics(font) = face(font).metrics

      def middle(font, scale) = face(font).middle(scale)

      private def face(font) = @faces[font.with(spacing: 0.0)] ||= made(font)

      private def made(font) = Face.of(@step, @step.CTFontCreateWithFontDescriptor(descriptor(font), font.size, nil))

      private def descriptor(font) = @step.CTFontDescriptorCreateWithAttributes(attributes(font))

      private def attributes(font) = { @step.const_get(:KCTFontFamilyNameAttribute) => family(font.family), @step.const_get(:KCTFontTraitsAttribute) => traits(font.weight) }

      private def traits(weight) = { @step.const_get(:KCTFontWeightTrait) => WEIGHTS.fetch(weight) { (weight - 400) / 500.0 } }

      private def family(name) = (name == "system-ui") ? @step.CTFontCopyFamilyName(@step.CTFontCreateUIFontForLanguage(@step.const_get(:KCTFontUIFontSystem), 0.0, nil)) : name.split(", ").first
    end
  end
end
