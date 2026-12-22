# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Curve
      BINOMIAL = [1, 3, 3, 1].freeze

      def self.weights(time) = BINOMIAL.each_with_index.map { |count, index| Curve.term(count, index, time) }

      def self.term(count, index, time) = count * ((1 - time) ** (3 - index)) * (time ** index)

      def initialize(start, controls) = @corners = [start, *controls.each_slice(2)]

      def points = (1..Polygons::STEPS).flat_map { point(Curve.weights(it.fdiv(Polygons::STEPS))) }

      private def point(weights) = [axis(weights, 0), axis(weights, 1)]

      private def axis(weights, index) = weights.each_with_index.sum(0.0) { |weight, corner| weight * @corners.fetch(corner).fetch(index) }
    end
  end
end
