# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"
require "tmpdir"
require "rostrum/projector"

# `require "step"` loads the stand-in in stand_in/.
$LOAD_PATH.unshift(File.join(__dir__, "stand_in"))

module Projection
  include Rostrum

  # Stands in for ffmpeg (Rostrum's tests have it): writes its
  # arguments to the file it writes, as JSON.
  FFMPEG = [Gem.ruby, File.expand_path("../../rostrum/test/stand_in/ffmpeg.rb", __dir__)].freeze

  # An empty mono WAVE file at 48 kHz, which asobi plays as a song.
  EMPTY_WAVE = ["RIFF", 36, "WAVE", "fmt ", 16, 1, 1, 48_000, 96_000, 2, 16, "data", 0].pack("a4Va4a4VvvVVvva4V")

  Wave = Data.define(:encoded)

  # A score that counts how often it is rendered.
  class Score
    attr_reader :calls

    def initialize = @calls = 0

    def call = (@calls += 1) && Wave.new(EMPTY_WAVE)
  end

  Wipe = Data.define(:width) do
    def at(time) = Rostrum::Rect.new(0.0, 0.0, width * time, 2.0)
  end

  # A camera that gives each picture as a frame of four bytes a pixel, and
  # measures every font alike. It shoots nothing when told it's empty.
  class Camera
    def initialize(empty: false) = @empty = empty

    def shoot(stage, pictures)
      pictures.each { yield Rostrum::Frame.new(stage.width, stage.height, :rgba, "\0".b * (4 * stage.width * stage.height)) } unless @empty
    end

    def metrics(font) = Rostrum::Metrics.new(ascent: font.size * 0.75, descent: font.size * 0.25, cap_height: font.size * 0.5)

    def width(text, font) = text.size * font.size * 0.6
  end

  # A StringIO that says it is a terminal.
  class Terminal < StringIO
    def tty? = true
  end

  STAGE = Stage.new(4, 2, Color.new(18, 16, 13))

  def film(camera) = Film.new(seconds: 0.05, stage: STAGE, scene: Wipe.new(camera.width("0", Font.new(family: "Menlo", size: 10.0))))

  def in_folder = Dir.mktmpdir("rostrum-projector-") { |folder| Dir.chdir(folder) { yield folder } }
end
