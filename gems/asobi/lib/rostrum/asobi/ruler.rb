# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    class Ruler
      class Measure < Data.define(:width, :metrics)
        def self.of(measured) = new(Float(measured.fetch("width")), metrics(measured))

        def self.metrics(measured) = Rostrum::Metrics.new(ascent: length(measured, "ascent"), descent: length(measured, "descent"), cap_height: length(measured, "cap_height"))

        def self.length(measured, name) = Float(measured.fetch(name))
      end

      def initialize(chrome)
        @chrome = chrome
        @metrics = {}
        @widths = {}
        @tab = nil
      end

      def metrics(font) = Specimen.new(font, "0").then { |specimen| @metrics.fetch(specimen.typeface) { measure(specimen).metrics } }

      def width(text, font) = Specimen.new(font, text).then { |specimen| @widths.fetch(specimen) { measure(specimen).width } }

      private def measure(specimen) = keep(specimen, Measure.of(measured(specimen)))

      private def measured(specimen) = tab.measure(specimen)

      private def tab = @tab ||= Chrome.start(@chrome).tab(Specimen::SIDE, Specimen::SIDE)

      private def keep(specimen, measure)
        measure.tap do
          @metrics[specimen.typeface] = it.metrics
          @widths[specimen] = it.width
        end
      end
    end
  end
end
