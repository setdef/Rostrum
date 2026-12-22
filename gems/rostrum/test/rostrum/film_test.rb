# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class FilmTest < Minitest::Test
  include Rostrum

  STAGE = Stage.new(width: 4, height: 2, background: Color::BLACK)

  # A scene that is a rectangle as far right as the time.
  Slide = Data.define do
    def at(time) = Rect.new(time, 0.0, 1.0, 1.0)
  end

  # A camera that notes each picture's rectangle and gives a frame of it.
  Notes = Data.define(:pictures) do
    def initialize(pictures: []) = super

    def shoot(stage, pictures) = pictures.each do |picture|
      self.pictures << picture
      yield Frame.new(stage.width, stage.height, :rgba, "\0".b * 4 * stage.width * stage.height)
    end
  end

  def film = Film.new(seconds: 0.05, stage: STAGE, scene: Slide.new)

  def test_a_film_has_its_length_times_its_frames_a_second_rounded = assert_equal 3, film.count

  def test_has_sixty_frames_a_second_unless_told = assert_equal 60, film.fps

  def test_each_frame_shows_its_time_to_the_microsecond = assert_equal [0.0, 0.016667, 0.033333], film.times.to_a

  def test_frames_come_as_fast_as_told = assert_equal [0.0, 0.04], Film.new(seconds: 0.08, stage: STAGE, scene: Slide.new, fps: 25).times.to_a

  def test_each_frames_picture_is_the_scenes_at_its_time = assert_equal [0.0, 0.016667, 0.033333], film.pictures.map(&:x).to_a

  def test_the_camera_shoots_each_frames_picture_on_the_stage_in_order
    camera = Notes.new
    frames = []
    film.shoot(camera) { frames << it }

    assert_equal [[0.0, 0.016667, 0.033333], [4] * 3], [camera.pictures.map(&:x), frames.map(&:width)]
  end

  def test_has_no_score_unless_given = assert_nil film.score
end

class StageTest < Minitest::Test
  include Rostrum

  STAGE = Stage.new(width: 4, height: 2, background: Color.new(red: 18, green: 16, blue: 13))

  def test_the_backdrop_is_the_whole_stage_in_its_background = assert_equal Styled.new(Look.new(fill: STAGE.background), Rect.new(0.0, 0.0, 4.0, 2.0)), STAGE.backdrop

  def test_a_frame_is_the_stages_size = assert_equal Frame.new(4, 2, :png, "png".b), STAGE.frame(:png, "png".b)
end
