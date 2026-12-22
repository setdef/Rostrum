# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# The command, as a film's executable runs it. Writing a video needs ffmpeg,
# so these tests give the projector a camera that shoots no frame, which
# fails the print before ffmpeg would start; BoothTest writes videos.
class ProjectorTest < Minitest::Test
  include Projection

  def setup = @score = Score.new

  def teardown = ::Asobi::Sketch.forget

  def test_help_prints_the_flags_and_exits_0_whatever_else_is_given
    out, status = command("--render", "--nonsense", "-h")

    assert_equal [0, true], [status, out.include?("--camera NAME")]
  end

  def test_help_names_every_camera = assert_includes command("--help", cameras: { "plain" => -> { Camera.new } }).first, "asobi, core_graphics, plain"

  def test_an_unknown_flag_exits_1_and_lists_the_flags
    _, status, err = command("--nonsense")

    assert_equal [1, true, true], [status, err.start_with?("invalid option: --nonsense"), err.include?("--output DIR")]
  end

  def test_an_unknown_argument_exits_1 = assert_equal [1, "film.rb isn't an argument the command takes"], command("film.rb").drop(1).then { [it[0], it[1].lines.first.chomp] }

  def test_an_unknown_camera_exits_1_and_lists_the_cameras = assert_equal [1, "There's no camera named metal. The cameras are asobi, core_graphics.\n"], command("--render", "--camera", "metal").drop(1)

  def test_a_camera_without_render_exits_1 = assert_equal [1, "--camera chooses the camera for --render, so it goes with --render\n"], command("--camera", "core_graphics").drop(1)

  def test_a_camera_whose_library_wont_load_exits_1_with_the_reason
    broken = { "metal" => -> { raise LoadError, "cannot load such file -- metal" } }

    assert_equal [1, "The metal camera won't load: cannot load such file -- metal\n"], command("--render", "--camera", "metal", cameras: broken).drop(1)
  end

  def test_a_film_cant_add_a_camera_by_a_name_the_projector_has
    error = assert_raises(ArgumentError) { Rostrum::Projector.new(name: "film", score: @score, cameras: { "asobi" => -> { Camera.new } }) { film(it) } }

    assert_equal "The projector already has a camera named asobi", error.message
  end

  def test_the_live_view_shows_the_film_measured_by_asobis_camera_with_its_score = in_folder do
    handed = nil
    out, = live { |camera| handed = camera }

    assert_equal [Rostrum::Asobi::Camera, "out/film.wav\n", true], [handed.class, out, ::Asobi::Sketch.reel.dig("song", "film")]
  end

  def test_the_live_view_writes_the_score_only_when_its_missing = in_folder do
    2.times { live }

    assert_equal [1, ::File.binread("out/film.wav")], [@score.calls, EMPTY_WAVE]
  end

  def test_the_live_view_writes_to_the_output_folder = in_folder { assert_equal "clips/film.wav\n", live("--output", "clips").first }

  def test_render_writes_the_score_and_hands_the_video_to_ffmpeg = in_folder do
    empty = Camera.new(empty: true)
    error = assert_raises(ArgumentError) { projector.render(empty, as: "lota") }

    assert_equal ["no frame came for ffmpeg to write", 1, true], [error.message, @score.calls, ::File.exist?("out/film.wav")]
  end

  def test_render_writes_to_the_folder_its_given = in_folder do
    assert_raises(ArgumentError) { projector.render(Camera.new(empty: true), as: "lota", output: "clips") }

    assert_path_exists "clips/film.wav"
  end

  def test_the_render_flag_shoots_with_the_camera_named = in_folder do
    cameras = { "plain" => -> { Camera.new(empty: true) } }

    assert_raises(ArgumentError) { capture_io { projector(cameras).run(%w[--render --camera plain]) } }
  end

  def test_choosing_core_graphics_loads_step_and_the_camera = assert_equal "Rostrum::CoreGraphics::Camera", Rostrum::Projector::Cameras.new({}).lineup(nil).camera("core_graphics").class.name

  def test_the_gem_loads_neither_core_graphics_nor_step
    loaded = IO.popen([Gem.ruby, "-e", 'require "rostrum/projector"; print [defined?(Rostrum::CoreGraphics), defined?(Step)].inspect'], &:read)

    assert_equal "[nil, nil]", loaded
  end

  private def projector(cameras = {}) = Rostrum::Projector.new(name: "film", score: @score, cameras:) { film(it) }

  private def command(*arguments, cameras: {})
    status = 0
    out, err = capture_io do
      projector(cameras).run(arguments)
    rescue SystemExit => e
      status = e.status
    end
    [out, status, err]
  end

  private def live(*arguments)
    ENV["ASOBI_LIVE"], before = "0", ENV.fetch("ASOBI_LIVE", nil)
    chrome = File.join(Dir.pwd, "chrome")
    capture_io { Rostrum::Projector.new(name: "film", score: @score) { |camera| yield camera if block_given?; film(Camera.new) }.run([*arguments, "--chrome", chrome]) }
  ensure
    ENV["ASOBI_LIVE"] = before
  end
end
