# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    class Screening < Data.define(:film, :score)
      def initialize(film:, score: nil)
        fps, frames = film.fps, film.count
        raise ArgumentError, "asobi's player shows #{Page::FPS} frames a second, not #{fps}" unless fps == Page::FPS

        raise ArgumentError, "asobi's player keeps #{Page::MINUTE} frames, and the film has #{frames}" if frames > Page::MINUTE

        super
      end

      def save(path) = on_page { |motion, setting| ::Asobi::Reel.save(motion, path, song: sound.song, **setting) }

      def show
        sound.play
        on_page { |motion, setting| ::Asobi::Sketch.show(motion, **setting) }
      end

      private def on_page(&) = Loop.of(film).screened(&)

      private def sound = Score.of(score)
    end

    class Score < Data.define(:path)
      @files = {}

      def self.of(path) = path ? new(File.expand_path(path)) : Silence

      def self.film?(path) = @files.key?(path)

      def self.mark(path) = @files[path] = true

      def song = ::Asobi::Song.open(marked)

      def play = ::Asobi::Sketch.play(marked)

      private def marked = path.tap { Score.mark(it) }

      module Entry
        def entry(*) = Score.film?(path) ? super.merge("film" => true) : super
      end
    end

    module Silence
      def self.song = nil

      def self.play = nil
    end
  end
end

module Asobi
  Song.prepend(Rostrum::Asobi::Score::Entry)
end
