# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class MeterTest < Minitest::Test
  include Projection

  Run = Data.define(:count)

  def test_shows_each_frame_shot_on_a_terminal
    shown = on_terminal { shoot(Rostrum::Projector::Meter.around(Camera.new, Run.new(3), "out/film.mp4")) }

    assert_equal "\rfilm.mp4: 1 of 3 frames\rfilm.mp4: 2 of 3 frames\rfilm.mp4: 3 of 3 frames\n", shown
  end

  def test_passes_on_every_frame
    frames = nil
    on_terminal { frames = shoot(Rostrum::Projector::Meter.around(Camera.new, Run.new(3), "film.mp4")) }

    assert_equal 3, frames.size
  end

  def test_shows_nothing_when_standard_error_is_no_terminal
    camera = Camera.new

    assert_same camera, Rostrum::Projector::Meter.around(camera, Run.new(3), "film.mp4")
  end

  private def shoot(camera) = [].tap { |frames| camera.shoot(STAGE, [Rostrum::Rect.new(0.0, 0.0, 1.0, 1.0)] * 3) { frames << it } }

  private def on_terminal
    $stderr, before = Terminal.new, $stderr
    yield
    $stderr.string
  ensure
    $stderr = before
  end
end
