# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Look < Data.define(:fill, :stroke, :stroke_width, :opacity, :effects)
    def initialize(fill: nil, stroke: nil, stroke_width: nil, opacity: nil, effects: []) = super

    def paints = { fill:, stroke:, stroke_width: }

    def inside(around) = with(**around.paints.merge(paints.compact))

    def layer? = [opacity, *effects].any?

    def fills? = fill.is_a?(Color)

    def strokes? = stroke.is_a?(Color)
  end

  class Shadow < Data.define(:right, :down, :blur, :color, :opacity)
    def initialize(color:, right: 0.0, down: 0.0, blur: 0.0, opacity: 1.0) = super

    def apply(layer) = layer.shadow(self)
  end

  class Clip < Data.define(:window)
    def apply(layer) = layer.clip(self)
  end
  Look::AROUND = Look.new(fill: Color::BLACK, stroke: :none, stroke_width: 1.0)
end
