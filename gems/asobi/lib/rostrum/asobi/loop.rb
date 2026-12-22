# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    class Loop < Data.define(:stage, :arts)
      def self.of(film) = new(film.stage, Writer.arts(clickable(film)))

      def self.clickable(film) = film.pictures.map { Rostrum::Group.new(pictures: [film.stage.backdrop, it]) }.to_a

      def frames = arts.size

      def setting = { on: Paints.css(stage.background), paper: [stage.width, stage.height], controls: false }

      def screened = yield(motion.when_clicked, { **setting, controls: true })

      def motion = ::Asobi::Circle.new(r: 1.0).animate(frames.fdiv(Page::FPS)) { |_, position| art_at(position) }

      def art_at(position) = centered(arts.fetch(index(position)))

      def index(position) = (position * frames).round

      def centered(art)
        left, up = stage.whole.middle
        art.move(left:, up:)
      end
    end
  end
end
