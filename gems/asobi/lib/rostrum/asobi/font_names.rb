# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    class FontNames < Data.define(:names)
      DEFAULTS = { weight: 400, spacing: 0.0 }.freeze

      def self.of(font) = new(::Asobi::FontTags::Tags.new(options(font)).font.to_s)

      def self.options(font) = { font: font.family, weight: font.weight, spacing: font.spacing }.reject { |name, value| DEFAULTS[name] == value }

      def font(size) = Rostrum::Font.new(family:, size:, weight:, spacing:)

      def to_s = names

      def family = names.gsub(::Asobi::FontTags::TAG, "")

      def weight = Integer(tags.fetch("weight", 400))

      def spacing = Float(tags.fetch("spacing", 0.0))

      private def tags = names.scan(::Asobi::FontTags::TAG).to_h
    end
  end
end
