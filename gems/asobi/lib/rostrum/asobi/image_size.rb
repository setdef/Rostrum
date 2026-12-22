# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

module Asobi
  class Image
    class Size < Data.define(:width, :height)
      def self.of(bytes, name)
        raise Image.error(:image_kind, got: name.inspect) unless PNG.match?(bytes)

        width, height = bytes.unpack("@16NN") #: [Integer, Integer]
        new(width, height)
      end

      def fit(across, along) = [across, along].zip(scaled(scale(across, along))).map { |wanted, natural| (wanted || natural).to_f } #: [Float, Float]

      def scaled(factor) = [width * factor, height * factor]

      def scale(across, along) = if across then across.fdiv(width) elsif along then along.fdiv(height) else 1.0 end
    end
  end
end
