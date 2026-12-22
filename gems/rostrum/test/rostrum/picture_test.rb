# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class PictureTest < Minitest::Test
  include Rostrum

  FONT = Font.new(family: "Menlo", size: 46.0)

  def test_a_painter_walks_a_picture_in_order_the_arrangements_first
    placed = Placed.new(Matrix.translation(10.0, 20.0), Rect.new(0.0, 0.0, 5.0, 5.0))
    styled = Styled.new(Look.new(opacity: 0.5), Words.new(text: "$", font: FONT, x: 0.0, y: 0.0))
    path = Path.new(commands: [[:move, 0.0, 0.0], [:line, 1.0, 1.0], [:close]])
    picture = Group.new(pictures: [placed, styled, path, Image.new(png: "".b, x: 0.0, y: 0.0, width: 16.0, height: 9.0)])
    notebook = Notebook.new
    picture.draw(notebook)

    assert_equal [[:group, 4], [:placed, 10.0], [:rect, 0.0], [:styled, 0.5], [:words, "$"], [:path, 3], [:image, 16.0]], notebook.notes
  end

  def test_a_color_is_opaque_unless_told = assert_in_delta 1.0, Color.new(red: 18, green: 16, blue: 13).alpha

  def test_black_is_no_light_at_all = assert_equal Color.new(0, 0, 0, 1.0), Color::BLACK

  def test_a_translation_only_moves = assert_equal [1.0, 0.0, 0.0, 1.0, 3.0, 4.0], Matrix.translation(3.0, 4.0).to_a

  def test_a_font_is_regular_and_unspaced_unless_told = assert_equal [400, 0.0], FONT.to_h.values_at(:weight, :spacing)

  def test_a_path_fills_by_the_nonzero_rule_unless_told = assert_equal :nonzero, Path.new(commands: []).fill_rule

  def test_a_look_changes_nothing_unless_told = assert_equal [nil, nil, nil, nil, []], Look.new.to_h.values

  def test_a_group_has_a_look_that_changes_nothing = assert_equal Look.new, Group.new(pictures: []).look

  def test_a_shadow_without_a_move_or_a_blur_is_opaque = assert_equal [0.0, 0.0, 0.0, 1.0], Shadow.new(color: Color::BLACK).to_h.values_at(:right, :down, :blur, :opacity)

  def test_a_rectangle_knows_its_middle = assert_equal [12.5, 25.0], Rect.new(10.0, 20.0, 5.0, 10.0).middle

  def test_an_image_knows_its_middle = assert_equal [0.0, 0.0], Image.new(png: "".b, x: -800.0, y: -450.0, width: 1600.0, height: 900.0).middle

  def test_a_clip_keeps_its_window = assert_equal Rect.new(0.0, 0.0, 1.0, 1.0), Clip.new(Rect.new(0.0, 0.0, 1.0, 1.0)).window
end

class LookTest < Minitest::Test
  include Rostrum

  RED = Color.new(red: 255, green: 0, blue: 0)

  def test_a_look_takes_what_it_lacks_from_around_it = assert_equal Look.new(fill: RED, stroke: :none, stroke_width: 2.0), Look.new(fill: RED, stroke_width: 2.0).inside(Look::AROUND)

  def test_a_look_keeps_its_opacity_and_effects_inside_another = assert_in_delta 0.5, Look.new(opacity: 0.5).inside(Look.new(opacity: 0.9)).opacity

  def test_around_everything_is_a_black_fill_and_no_line = assert_equal [Color::BLACK, :none, 1.0], Look::AROUND.to_h.values_at(:fill, :stroke, :stroke_width)

  def test_an_opacity_or_an_effect_makes_a_layer = assert_equal [false, true, true], [Look.new, Look.new(opacity: 1.0), Look.new(effects: [Clip.new(Rect.new(0.0, 0.0, 1.0, 1.0))])].map(&:layer?)

  def test_none_and_nothing_paint_nothing = assert_equal [true, true, false, false, false, false], [Look.new(fill: RED, stroke: RED), Look.new(fill: :none, stroke: :none), Look.new].flat_map { [it.fills?, it.strokes?] }

  def test_a_colors_fractions_are_from_0_to_1 = assert_equal [1.0, 0.0, 0.2, 0.5], Color.new(red: 255, green: 0, blue: 51, alpha: 0.5).fractions

  def test_a_faded_color_is_less_opaque = assert_in_delta 0.25, RED.faded(0.25).alpha

  def test_a_matrix_stretches_by_the_root_of_its_determinant = assert_in_delta 2.0, Matrix.new(2.0, 0.0, 0.0, -2.0, 5.0, 5.0).stretch

  def test_a_styled_picture_is_one_picture_in_a_look = assert_equal [Rect.new(0.0, 0.0, 1.0, 1.0)], Styled.new(Look.new, Rect.new(0.0, 0.0, 1.0, 1.0)).pictures

  def test_an_effect_hands_itself_to_the_layer
    layer = Struct.new(:got) do
      def shadow(shadow) = self.got = [:shadow, shadow.blur]
      def clip(clip) = self.got = [:clip, clip.window.x]
    end.new

    assert_equal [[:shadow, 2.0], [:clip, 3.0]], [Shadow.new(color: RED, blur: 2.0), Clip.new(Rect.new(3.0, 0.0, 1.0, 1.0))].map { it.apply(layer) && layer.got }
  end

  def test_a_rect_is_its_corner_and_its_size = assert_equal [1.0, 2.0, 3.0, 4.0], Rect.new(1.0, 2.0, 3.0, 4.0).to_a
end
