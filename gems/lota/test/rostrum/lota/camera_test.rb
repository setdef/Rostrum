# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "tmpdir"
require "test_helper"

# What the camera asks of Lota's graphics, through a stand-in for Lota,
# which draws only in a game's window.
class CameraTest < Minitest::Test
  include Rostrum

  STAGE = Stage.new(4, 2, Color.new(red: 51, green: 0, blue: 255))
  RED = Color.new(red: 255, green: 0, blue: 0)
  SQUARE = Rect.new(0.0, 0.0, 2.0, 2.0)
  FONT_FILE = File.join(Dir.mktmpdir("rostrum-lota-"), "Menlo.ttf").tap { File.binwrite(it, "font") }
  MENLO = Font.new(family: "Menlo", size: 46.0)
  Minitest.after_run { FileUtils.rm_rf(File.dirname(FONT_FILE)) }

  def setup = @lota = StandInLota.new

  def test_each_frame_is_the_canvass_pixels_raw
    frames = []
    shoot(Group.new(pictures: []), Group.new(pictures: [])) { frames << it }

    assert_equal [Frame.new(4, 2, :rgba, "\x7F".b * 32)] * 2, frames
  end

  def test_a_frame_is_drawn_on_a_canvas_with_a_stencil_over_the_stages_backdrop
    expected = [
      [:push, :all],
      [:set_canvas, StandInLota::Canvas.new(4, 2, msaa: 8), { depthstencil: true }],
      [:color=, [0.2, 0.0, 1.0, 1.0]],
      [:polygon, :fill, [0.0, 0.0, 4.0, 0.0, 4.0, 2.0, 0.0, 2.0]],
]

    assert_equal expected, shoot(Group.new(pictures: [])).first(4)
  end

  def test_a_shape_is_filled_black_unless_told = assert_equal [[:color=, [0.0, 0.0, 0.0, 1.0]], [:polygon, :fill, [0.0, 0.0, 2.0, 0.0, 2.0, 2.0, 0.0, 2.0]]], draw(SQUARE)

  def test_a_line_is_drawn_round_the_shape_at_its_width
    calls = draw(Styled.new(Look.new(fill: :none, stroke: RED, stroke_width: 7.0), SQUARE))

    assert_equal [[:color=, [1.0, 0.0, 0.0, 1.0]], [:line_width=, 7.0], [:polygon, :line, [0.0, 0.0, 2.0, 0.0, 2.0, 2.0, 0.0, 2.0]]], calls
  end

  def test_a_curve_is_drawn_as_points_along_it
    path = Path.new(commands: [[:move, 0.0, 0.0], [:line, 1.0, 0.0], [:cubic, 1.0, 1.0, 0.0, 1.0, 0.0, 0.5], [:close], [:move, 9.0, 9.0]])
    points = draw(path).last.last

    assert_equal [36, [0.0, 0.0, 1.0, 0.0], [0.0, 0.5]], [points.size, points.first(4), points.last(2)]
  end

  def test_a_placed_picture_is_drawn_under_its_matrix
    calls = draw(Placed.new(Matrix.translation(5.0, 6.0), SQUARE))

    assert_equal [[:push], [:apply_transform, StandInLota::Transform.new([1.0, 0.0, 0.0, 5.0, 0.0, 1.0, 0.0, 6.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0])]], calls.first(2)
  end

  def test_words_are_centered_on_their_point_between_their_lines
    calls = draw(Words.new(text: "ab", font: MENLO, x: 100.0, y: 50.0))

    assert_equal [:print, "ab", StandInLota::Font.new(["Menlo.ttf", 4], 46.0, 1.0), 90.0, 50.0 + 14.0 - 37.0], calls.last
  end

  def test_spaced_words_are_drawn_letter_by_letter = assert_equal [88.0, 100.0], draw(Words.new(text: "ab", font: MENLO.with(spacing: 2.0), x: 100.0, y: 50.0)).select { it.first == :print }.map { it[3] }

  def test_outlined_words_are_drawn_round_a_ring_as_wide_as_the_line
    lefts = draw(Styled.new(Look.new(fill: :none, stroke: RED, stroke_width: 4.0), Words.new(text: "a", font: MENLO, x: 100.0, y: 50.0))).select { it.first == :print }.map { it[3] }

    assert_equal [16, 97.0, 93.0], [lefts.size, lefts.max.round(6), lefts.min.round(6)]
  end

  def test_an_image_is_stretched_over_its_rectangle
    expected = [[:color=, [1.0, 1.0, 1.0, 1.0]], [:draw, StandInLota::Picture.new(["image.png", 3]), 1.0, 2.0, 0.0, 2.0, 2.0]]

    assert_equal expected, draw(Image.new(png: "png".b, x: 1.0, y: 2.0, width: 8.0, height: 4.0))
  end

  def test_an_opacity_fades_each_part = assert_equal [:color=, [0.0, 0.0, 0.0, 0.5]], draw(Group.new(pictures: [SQUARE], look: Look.new(opacity: 0.5))).first

  def test_a_shadow_is_the_parts_again_in_its_color_moved
    shadow = Shadow.new(color: RED, right: 3.0, down: 4.0, opacity: 0.5)
    calls = draw(Group.new(pictures: [SQUARE], look: Look.new(effects: [shadow])))

    assert_equal [
      [:push],
      [:apply_transform, StandInLota::Transform.new([1.0, 0.0, 0.0, 3.0, 0.0, 1.0, 0.0, 4.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0])],
      [:color=, [1.0, 0.0, 0.0, 0.5]],
], calls.first(3)
  end

  def test_a_clip_draws_its_window_into_the_stencil_and_then_tests_it
    triangle = Path.new(commands: [[:move, 0.0, 0.0], [:line, 1.0, 0.0], [:line, 0.0, 1.0], [:close]])
    window = Group.new(pictures: [
      Placed.new(Matrix.translation(1.0, 1.0), Styled.new(Look.new, SQUARE)),
      Words.new(text: "a", font: MENLO, x: 0.0, y: 0.0),
      Image.new(png: "".b, x: 0.0, y: 0.0, width: 1.0, height: 1.0),
      triangle,
])
    calls = draw(Group.new(pictures: [], look: Look.new(effects: [Clip.new(window)]))).map(&:first)

    assert_equal [:stencil_mode=, :push, :apply_transform, :polygon, :pop, :polygon, :polygon, :stencil_mode=, :stencil_mode=], calls
  end

  def test_a_fonts_metrics_are_its_ascent_its_descent_below_the_baseline_and_the_height_of_its_capitals = assert_equal Metrics.new(ascent: 37.0, descent: 9.0, cap_height: 34.0), camera.metrics(MENLO)

  def test_the_height_of_the_capitals_is_in_pixels_not_in_the_displays_dots
    @lota = StandInLota.new(dpi_scale: 2.0)

    assert_equal Metrics.new(ascent: 37.0, descent: 9.0, cap_height: 34.5), camera.metrics(MENLO)
  end

  def test_the_width_of_text_is_the_width_the_words_are_centered_by = assert_equal [20.0, 24.0, 10.0], [camera.width("ab", MENLO), camera.width("ab", MENLO.with(spacing: 2.0)), camera.width("0", MENLO)]

  def test_words_stand_on_the_baseline_when_drawn_at_the_metrics_middle
    top = draw(Words.new(text: "ab", font: MENLO, x: 100.0, y: camera.metrics(MENLO).middle(300.0))).last.last

    assert_equal 300.0, top + camera.metrics(MENLO).ascent
  end

  def test_each_font_is_measured_once
    camera.metrics(MENLO)
    camera.metrics(MENLO)
    camera.width("a", MENLO)
    shoot(Words.new(text: "a", font: MENLO, x: 0.0, y: 0.0))

    assert_equal [StandInLota::Font, StandInLota::Rasterizer], @lota.const_get(:Graphics).made.map(&:class)
  end

  private def camera = @camera ||= Rostrum::Lota::Camera.new(lota: @lota, fonts: { "Menlo" => FONT_FILE })

  private def shoot(*pictures, &frame)
    camera.shoot(STAGE, pictures, &frame || proc {})
    @lota.const_get(:Graphics).calls
  end

  # The calls that drew +picture+: after the backdrop, before the frame is read.
  private def draw(picture) = shoot(picture).drop(4)[0...-1]
end
