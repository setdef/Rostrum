# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Encoder < Data.define(:output, :fps, :sound)
    QUIET = %w[-v error -y].freeze
    AUDIO = %w[-c:a aac -b:a 192k].freeze

    def self.input(frame) = (frame.format == :png) ? %w[-f image2pipe -c:v png] : ["-f", "rawvideo", "-pixel_format", "rgba", "-video_size", "#{frame.width}x#{frame.height}"]

    def initialize(output:, fps:, sound: nil) = super

    def command(frame) = [*output.ffmpeg, *QUIET, *frames(frame), *score, *output.options, output.path]

    def open(frame) = IO.popen(command(frame), "wb")

    def close(pipe)
      pipe.close
      status = Process.last_status #: Process::Status
      raise IOError, "ffmpeg couldn't write #{output.path}: #{status}" unless status.success?
    end

    private def frames(frame) = [*Encoder.input(frame), "-framerate", fps.to_s, "-i", "pipe:0"]

    private def score = sound ? ["-i", sound, *AUDIO] : []
  end

  class Recording
    def initialize(encoder)
      @encoder = encoder
      @pipe = nil
    end

    def record(film, camera)
      film.shoot(camera) { self << it }
      close
    end

    def close_after(frame)
      self << frame
      close
    end

    def <<(frame) = (@pipe ||= @encoder.open(frame)).write(frame.bytes)

    def close = @encoder.close(@pipe || raise(ArgumentError, "no frame came for ffmpeg to write"))
  end
end
