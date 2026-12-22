# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Print < Data.define(:path, :wave, :ffmpeg)
    BT709 = "scale=out_color_matrix=bt709:out_range=tv,setparams=color_primaries=bt709:color_trc=bt709:colorspace=bt709:range=tv"
    OPTIONS = ["-vf", BT709, "-c:v", "libx264", "-preset", "slow", "-crf", "16", "-pix_fmt", "yuv420p", "-movflags", "+faststart"].freeze

    def initialize(path:, wave: path.sub(/(\.\w+)?\z/, ".wav"), ffmpeg: ["ffmpeg"]) = super

    def options = OPTIONS

    def make(film, camera) = Recording.new(Encoder.new(output: self, fps: film.fps, sound: soundtrack(film.score))).record(film, camera)

    private def soundtrack(score) = score && wave.tap { File.binwrite(it, score.encoded) }
  end

  class Still < Data.define(:path, :ffmpeg)
    OPTIONS = %w[-frames:v 1 -update 1].freeze

    def initialize(path:, ffmpeg: ["ffmpeg"]) = super

    def options = OPTIONS

    def make(frame) = Recording.new(Encoder.new(output: self, fps: 1)).close_after(frame)
  end
end
