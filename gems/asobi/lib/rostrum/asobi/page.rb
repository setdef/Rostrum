# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    class Page < Data.define(:stage, :arts)
      include Saved

      FPS = ::Asobi::Canvas::FPS
      MINUTE = ::Asobi::Canvas::MAX_FRAMES

      def self.all(stage, pictures) = pictures.each_slice(MINUTE).lazy.map { |batch| new(stage, Writer.arts(batch)) }

      def html = ::Asobi::Reel.html(reel)

      def reel = loop.then { |looped| whole(::Asobi::Reel.of(looped.motion, **looped.setting)) }

      def whole(reel) = (reel.dig("frames", 0).size == frames) ? reel : raise(ArgumentError, "asobi kept fewer than the #{frames} frames of the page")

      def frames = arts.size

      def frame(png) = Rostrum::Frame.new(stage.width, stage.height, :png, png)

      def loop = Loop.new(stage, arts)
    end
  end
end
