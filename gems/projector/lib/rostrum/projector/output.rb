# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Projector
    class Output < Data.define(:folder, :name, :ffmpeg)
      def initialize(folder:, name:, ffmpeg: ["ffmpeg"]) = super

      def wave = file("#{name}.wav")

      def page = file("#{name}.html")

      def video(camera = nil) = file("#{[name, *camera].join('-')}.mp4")

      def write_once(feature) = File.exist?(wave) || write(feature.wave)

      def write(score) = written(wave) { File.binwrite(it, score.encoded) }

      def record(film, camera, video) = film.tap { written(wave, video) { film_print(it).make(film, Meter.around(camera, film, it)) } }

      def save(screening) = written(page) { screening.save(it) }

      private def film_print(video) = Rostrum::Print.new(path: video, wave:, ffmpeg:)

      private def written(*paths)
        FileUtils.mkdir_p(folder)
        yield paths.last
        paths.each { puts it }
      end

      private def file(base) = File.join(folder, base)
    end
  end
end
