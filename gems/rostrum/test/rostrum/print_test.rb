# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "json"
require "tmpdir"
require "test_helper"

class PrintTest < Minitest::Test
  include Rostrum

  FFMPEG = [Gem.ruby, File.join(__dir__, "../stand_in/ffmpeg.rb")].freeze
  STAGE = Stage.new(width: 4, height: 2, background: Color::BLACK)
  Score = Data.define(:encoded)

  # A scene of nothing in particular.
  Empty = Data.define do
    def at(_time) = Group.new(pictures: [])
  end

  # A camera that gives a frame in +format+ of each picture.
  Plain = Data.define(:format) do
    def shoot(stage, pictures) = pictures.each { yield Frame.new(stage.width, stage.height, format, "\1".b * 32) }
  end

  def film(seconds: 0.05, score: nil) = Film.new(seconds:, stage: STAGE, scene: Empty.new, score:)

  def test_pipes_every_frame_to_ffmpeg = in_folder do |folder|
    assert_equal 96, ffmpeg(folder, film).fetch("bytes")
  end

  def test_a_score_goes_to_a_wave_file_beside_the_video_and_into_it = in_folder do |folder|
    arguments = ffmpeg(folder, film(score: Score.new("RIFF")))["arguments"]

    assert_equal ["RIFF", true], [File.read(File.join(folder, "film.wav")), arguments.each_cons(2).include?(["-i", File.join(folder, "film.wav")])]
  end

  def test_the_wave_file_goes_where_told = in_folder do |folder|
    Print.new(path: File.join(folder, "film.mp4"), wave: File.join(folder, "score.wav"), ffmpeg: FFMPEG).make(film(score: Score.new("RIFF")), Plain.new(:rgba))

    assert_path_exists File.join(folder, "score.wav")
  end

  def test_a_silent_film_makes_a_silent_video = in_folder do |folder|
    arguments = ffmpeg(folder, film).fetch("arguments")

    refute_includes arguments, "aac"
  end

  def test_a_failing_ffmpeg_fails_the_print = in_folder do |folder|
    error = assert_raises(IOError) { Print.new(path: File.join(folder, "broken.mp4"), ffmpeg: FFMPEG).make(film, Plain.new(:rgba)) }

    assert_match(/couldn't write .*broken.mp4/, error.message)
  end

  def test_a_film_without_frames_makes_no_video = in_folder do |folder|
    assert_raises(ArgumentError) { Print.new(path: File.join(folder, "film.mp4"), ffmpeg: FFMPEG).make(film(seconds: 0.0), Plain.new(:rgba)) }
  end

  def test_runs_ffmpeg_by_its_name_unless_told = assert_equal ["ffmpeg"], Print.new(path: "film.mp4").ffmpeg

  def test_a_video_without_an_extension_gets_a_wave_file_beside_it = assert_equal "out/film.wav", Print.new(path: "out/film").wave

  private def ffmpeg(folder, film, camera: Plain.new(:rgba))
    Print.new(path: File.join(folder, "film.mp4"), ffmpeg: FFMPEG).make(film, camera)
    JSON.parse(File.read(File.join(folder, "film.mp4")))
  end

  private def in_folder(&) = Dir.mktmpdir("rostrum-", &)
end

class EncoderTest < Minitest::Test
  include Rostrum

  VIDEO = [*Print::OPTIONS, "film.mp4"].freeze

  def test_raw_frames_go_in_at_their_size_and_rate_and_come_out_as_h264_in_bt709
    command = Encoder.new(output: Print.new(path: "film.mp4"), fps: 60).command(Frame.new(4, 2, :rgba, "".b))

    assert_equal ["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pixel_format", "rgba", "-video_size", "4x2", "-framerate", "60", "-i", "pipe:0", *VIDEO], command
  end

  def test_png_frames_go_in_as_images_at_their_rate
    command = Encoder.new(output: Print.new(path: "film.mp4", ffmpeg: ["/opt/ffmpeg"]), fps: 24).command(Frame.new(4, 2, :png, "".b))

    assert_equal ["/opt/ffmpeg", "-v", "error", "-y", "-f", "image2pipe", "-c:v", "png", "-framerate", "24", "-i", "pipe:0", *VIDEO], command
  end

  def test_a_sound_goes_in_after_the_frames_and_comes_out_as_aac
    command = Encoder.new(output: Print.new(path: "film.mp4"), fps: 60, sound: "film.wav").command(Frame.new(4, 2, :png, "".b))

    assert_equal ["-i", "film.wav", "-c:a", "aac", "-b:a", "192k", "-vf"], command[12, 7]
  end

  def test_the_video_is_h264_in_bt709_ready_to_stream
    bt709 = "scale=out_color_matrix=bt709:out_range=tv,setparams=color_primaries=bt709:color_trc=bt709:colorspace=bt709:range=tv"

    assert_equal ["-vf", bt709, "-c:v", "libx264", "-preset", "slow", "-crf", "16", "-pix_fmt", "yuv420p", "-movflags", "+faststart"], Print::OPTIONS
  end

  def test_a_still_is_one_frame_written_once = assert_equal %w[-frames:v 1 -update 1 still.png], Encoder.new(output: Still.new(path: "still.png"), fps: 60).command(Frame.new(4, 2, :png, "".b)).last(5)
end

class StillTest < Minitest::Test
  include Rostrum

  # A camera that gives one red pixel of each picture, raw.
  Red = Data.define(:shot) do
    def initialize(shot: []) = super

    def shoot(_stage, pictures) = pictures.each do |picture|
      shot << picture
      yield Frame.new(1, 1, :rgba, "\xFF\0\0\xFF".b)
    end
  end

  def test_a_still_is_one_frame_of_the_scene_at_a_time
    camera = Red.new
    Film.new(seconds: 9.0, stage: Stage.new(1, 1, Color::BLACK), scene: Data.define { def at(time) = time }.new).still(camera, 4.5)

    assert_equal [4.5], camera.shot
  end

  def test_a_still_goes_to_ffmpeg_as_one_frame = Dir.mktmpdir("rostrum-") do |folder|
    path = File.join(folder, "still.png")
    Still.new(path:, ffmpeg: PrintTest::FFMPEG).make(Frame.new(1, 1, :rgba, "\xFF\0\0\xFF".b))

    assert_equal 4, JSON.parse(File.read(path)).fetch("bytes")
  end
end
