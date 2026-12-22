# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class ReaderTest < Minitest::Test
  include Rostrum

  Reader = Rostrum::Asobi::Reader

  def test_words_keep_their_font_its_weight_and_its_spacing
    words = Reader.picture(text("ruby", font: "Menlo", size: 46, weight: :bold, spacing: 2))

    assert_equal Font.new(family: "Menlo", size: 46.0, weight: 700, spacing: 2.0), words.font
  end

  def test_words_without_tags_are_regular_and_unspaced = assert_equal [400, 0.0], Reader.picture(text("ruby", font: "Menlo")).font.then { [it.weight, it.spacing] }

  def test_a_shape_asobi_centers_lies_around_the_origin = assert_equal Rect.new(-15.0, -10.0, 30.0, 20.0), Reader.picture(rect)

  def test_an_image_keeps_its_png_and_where_it_lies = assert_equal [Red::PNG, -2.0, -1.0, 4.0, 2.0], Reader.picture(image(Red::PATH)).to_h.values

  def test_a_look_keeps_its_colors_line_and_opacity
    look = Reader.picture(rect.outlined("#ff5f52", width: 7).opacity(0.5)).look

    assert_equal [:none, Color.new(255, 95, 82, 1.0), 7.0, 0.5], [look.fill, look.stroke, look.stroke_width, look.opacity]
  end

  def test_a_shadow_keeps_its_move_blur_color_and_opacity
    shadow = Reader.picture(rect.shadowed(down: 2, right: 1, blur: 3, color: :black, opacity: 0.4)).look.effects.first

    assert_equal Shadow.new(right: 1.0, down: 2.0, blur: 3.0, color: Color::BLACK, opacity: 0.4), shadow
  end

  def test_a_clip_keeps_its_window = assert_equal Rect.new(-5.0, -5.0, 10.0, 10.0), Reader.picture(rect.clipped_by(rect(width: 10, height: 10))).look.effects.first.window

  def test_a_move_keeps_its_matrix = assert_equal Matrix.translation(3.0, 4.0), Reader.picture(rect.move(right: 3, down: 4)).matrix

  def test_nothing_is_an_empty_group = assert_equal Group.new(pictures: []), Reader.nothing

  REFUSED = {
    "a circle" => -> { circle },
    "an ellipse" => -> { ellipse },
    "a gradient" => -> { rect.colored(from: :red, to: :blue) },
    "the effect glow" => -> { rect.glowing },
    "a part that reacts" => -> { circle.pulse.when_clicked },
  }.freeze

  def test_what_rostrum_cant_hold_is_refused_by_name = REFUSED.each do |what, picture|
    assert_includes assert_raises(Rostrum::Asobi::Unsupported) { Reader.picture(instance_exec(&picture)) }.message, what
  end

  def test_a_look_rostrum_cant_hold_is_refused = assert_raises(Rostrum::Asobi::Unsupported) { Reader.picture(rect.blended(:screen)) }

  def test_words_lined_up_by_an_edge_are_refused = assert_raises(Rostrum::Asobi::Unsupported) { Reader.text("ruby", 16.0, "Menlo", :left, 0.0, 0.0) }
end
