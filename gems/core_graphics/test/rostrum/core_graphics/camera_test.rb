# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# What the camera asks of Core Graphics and Core Text, through a stand-in for
# Step, which runs only on a Mac. The calls are as Step receives them, the
# bitmap's context left out.
class CameraTest < Minitest::Test
  include Rostrum

  STAGE = Stage.new(4, 2, Color.new(red: 18, green: 16, blue: 13))
  MENLO = Font.new(family: "Menlo", size: 46.0)
  RED = Color.new(red: 255, green: 0, blue: 0)
  SQUARE = Rect.new(0.0, 0.0, 2.0, 2.0)

  def setup = @step = StandInStep.new

  def test_loads_the_frameworks_it_draws_with = assert_equal [[:framework, "CoreGraphics"], [:framework, "CoreText"], [:framework, "ImageIO"]], shoot.named(:framework)

  def test_each_frame_is_the_bitmaps_pixels_raw
    frames = []
    shoot(Group.new(pictures: []), Group.new(pictures: [])) { frames << it }

    assert_equal [Frame.new(4, 2, :rgba, "\x7F".b * 32)] * 2, frames
  end

  def test_a_frame_is_drawn_from_the_top_left_on_the_stages_backdrop
    expected = [
      [:CGContextSaveGState],
      [:CGContextConcatCTM, [:CGAffineTransform, 1.0, 0.0, 0.0, -1.0, 0.0, 2.0]],
      [:CGContextBeginPath],
      [:CGContextAddRect, [:CGRect, 0.0, 0.0, 4.0, 2.0]],
      [:CGContextSetRGBFillColor, 18 / 255.0, 16 / 255.0, 13 / 255.0, 1.0],
      [:CGContextDrawPath, 0],
]

    assert_equal expected, calls(shoot(Group.new(pictures: [])).calls).drop_while { it != [:CGContextSaveGState] }.first(6)
  end

  def test_a_shape_is_filled_black_unless_told = assert_equal [[:CGContextBeginPath], [:CGContextAddRect, [:CGRect, 0.0, 0.0, 2.0, 2.0]], [:CGContextSetRGBFillColor, 0.0, 0.0, 0.0, 1.0], [:CGContextDrawPath, 0]], draw(SQUARE)

  def test_a_line_alone_is_stroked_at_its_width
    lined = Styled.new(Look.new(fill: :none, stroke: RED, stroke_width: 7.0), SQUARE)

    assert_equal [[:CGContextSetRGBStrokeColor, 1.0, 0.0, 0.0, 1.0], [:CGContextSetLineWidth, 7.0], [:CGContextDrawPath, 2]], draw(lined).last(3)
  end

  def test_a_path_is_traced_and_filled_by_its_rule
    path = Path.new(commands: [[:move, 0.0, 0.0], [:line, 1.0, 0.0], [:cubic, 1.0, 1.0, 0.0, 1.0, 0.0, 0.5], [:close]], fill_rule: :evenodd)
    traced = [[:CGContextMoveToPoint, 0.0, 0.0], [:CGContextAddLineToPoint, 1.0, 0.0], [:CGContextAddCurveToPoint, 1.0, 1.0, 0.0, 1.0, 0.0, 0.5], [:CGContextClosePath]]

    assert_equal [*traced, [:CGContextSetRGBFillColor, 0.0, 0.0, 0.0, 1.0], [:CGContextDrawPath, 1]], draw(path).drop(1)
  end

  def test_a_shape_neither_filled_nor_stroked_isnt_painted = refute_includes draw(Styled.new(Look.new(fill: :none), SQUARE)).map(&:first), :CGContextDrawPath

  def test_a_placed_picture_is_drawn_under_its_matrix
    expected = [[:CGContextSaveGState], [:CGContextConcatCTM, [:CGAffineTransform, 1.0, 0.0, 0.0, 1.0, 5.0, 6.0]], [:CGContextBeginPath]]

    assert_equal expected, draw(Placed.new(Matrix.translation(5.0, 6.0), SQUARE)).first(3)
  end

  def test_words_stand_upright_centered_on_their_point_between_their_lines_rounded_to_pixels
    words = context(draw(Words.new(text: "$", font: MENLO, x: 100.0, y: 50.0)))

    assert_equal [[:CGContextSaveGState], [:CGContextConcatCTM, [:CGAffineTransform, 1.0, 0.0, 0.0, -1.0, 85.0, 53.5]]], words.first(2)
  end

  def test_filled_words_are_drawn_filled_from_their_own_origin
    expected = [[:CGContextSetRGBFillColor, 0.0, 0.0, 0.0, 1.0], [:CGContextSetTextDrawingMode, 0], [:CGContextSetTextPosition, 0.0, 0.0]]

    assert_equal expected, context(draw(Words.new(text: "$", font: MENLO, x: 0.0, y: 0.0)))[2, 3]
  end

  def test_outlined_words_are_stroked = assert_includes draw(Styled.new(Look.new(fill: :none, stroke: RED, stroke_width: 16.0), Words.new(text: "$", font: MENLO, x: 0.0, y: 0.0))), [:CGContextSetTextDrawingMode, 1]

  def test_words_neither_filled_nor_stroked_arent_drawn = refute_includes draw(Styled.new(Look.new(fill: :none), Words.new(text: "$", font: MENLO, x: 0.0, y: 0.0))).map(&:first), :CTLineDraw

  def test_words_are_set_in_their_family_at_their_weight
    draw(Words.new(text: "$", font: MENLO.with(weight: 700), x: 0.0, y: 0.0))

    assert_equal({ KCTFontFamilyNameAttribute: "Menlo", KCTFontTraitsAttribute: { KCTFontWeightTrait: 0.4 } }, descriptor)
  end

  def test_the_system_font_is_the_one_core_text_gives
    draw(Words.new(text: "$", font: MENLO.with(family: "system-ui", weight: 450), x: 0.0, y: 0.0))

    assert_equal({ KCTFontFamilyNameAttribute: ".AppleSystemUIFont", KCTFontTraitsAttribute: { KCTFontWeightTrait: 0.1 } }, descriptor)
  end

  def test_words_are_spaced_as_told
    draw(Words.new(text: "$", font: MENLO.with(spacing: 0.75), x: 0.0, y: 0.0))

    assert_in_delta 0.75, @step.named(:CTLineCreateWithAttributedString).first.last.last.fetch(:KCTKernAttributeName)
  end

  def test_a_font_is_made_once_for_every_spacing
    draw(Group.new(pictures: [Words.new(text: "a", font: MENLO, x: 0.0, y: 0.0), Words.new(text: "b", font: MENLO.with(spacing: 2.0), x: 0.0, y: 0.0)]))

    assert_equal 1, @step.named(:CTFontCreateWithFontDescriptor).size
  end

  def test_it_measures_a_font_as_core_text_does = assert_equal Metrics.new(ascent: 9.3, descent: 2.4, cap_height: 6.5), camera.metrics(MENLO)

  def test_it_measures_each_font_once_whatever_its_spacing_and_however_often_it_is_asked
    [MENLO, MENLO.with(spacing: 2.0), MENLO].each { camera.metrics(it) }

    assert_equal [1, 1, 1], %i[CTFontGetAscent CTFontGetDescent CTFontGetCapHeight].map { @step.named(it).size }
  end

  def test_a_font_that_differs_in_weight_is_measured_again
    [MENLO, MENLO.with(weight: 700)].each { camera.metrics(it) }

    assert_equal 2, @step.named(:CTFontGetAscent).size
  end

  def test_the_measurements_drawing_uses_are_the_ones_it_gives
    shooter = camera
    shooter.metrics(MENLO)
    shooter.shoot(STAGE, [Words.new(text: "$", font: MENLO, x: 0.0, y: 0.0)]) { nil }

    assert_equal 1, @step.named(:CTFontGetAscent).size
  end

  def test_it_measures_text_by_the_width_of_the_line_it_draws
    assert_in_delta 30.0, camera.width("ab", MENLO.with(spacing: 0.75))
    assert_equal [:CTLineCreateWithAttributedString, [:NSAttributedString, "ab", { KCTFontAttributeName: :CTFontCreateWithFontDescriptor, KCTForegroundColorFromContextAttributeName: true, KCTKernAttributeName: 0.75 }]], @step.named(:CTLineCreateWithAttributedString).first
  end

  def test_an_image_is_drawn_upright_over_its_rectangle
    expected = [
      [:CGContextSaveGState],
      [:CGContextConcatCTM, [:CGAffineTransform, 1.0, 0.0, 0.0, -1.0, 1.0, 6.0]],
      [:CGImageSourceCreateWithData, [:NSData, "png", 3], nil],
      [:CGImageSourceCreateImageAtIndex, :CGImageSourceCreateWithData, 0, nil],
      [:CGContextDrawImage, [:CGRect, 0.0, 0.0, 3.0, 4.0], :CGImageSourceCreateImageAtIndex],
]

    assert_equal expected, draw(Image.new(png: "png".b, x: 1.0, y: 2.0, width: 3.0, height: 4.0)).first(5)
  end

  def test_an_opacity_fades_one_layer
    expected = [[:CGContextSaveGState], [:CGContextSetAlpha, 0.5], [:CGContextBeginTransparencyLayer, nil], [:CGContextEndTransparencyLayer], [:CGContextRestoreGState]]

    assert_equal expected, draw(Group.new(pictures: [], look: Look.new(opacity: 0.5)))
  end

  def test_a_shadow_is_moved_and_blurred_in_device_pixels
    shadow = Shadow.new(color: RED, right: 1.0, down: 2.0, blur: 3.0, opacity: 0.5)

    assert_equal [[:CGColorCreateSRGB, 1.0, 0.0, 0.0, 0.5], [:CGContextSetShadowWithColor, [:CGSize, 2.0, -4.0], 12.0, :CGColorCreateSRGB]], draw(Group.new(pictures: [], look: Look.new(effects: [shadow])))[2, 2]
  end

  def test_a_clip_keeps_what_its_windows_shapes_cover
    window = Group.new(pictures: [Placed.new(Matrix.translation(1.0, 1.0), Styled.new(Look.new, SQUARE))])
    expected = [
      [:CGContextBeginPath],
      [:CGContextSaveGState],
      [:CGContextConcatCTM, [:CGAffineTransform, 1.0, 0.0, 0.0, 1.0, 1.0, 1.0]],
      [:CGContextAddRect, [:CGRect, 0.0, 0.0, 2.0, 2.0]],
      [:CGContextRestoreGState],
      [:CGContextClip],
]

    assert_equal expected, draw(Group.new(pictures: [], look: Look.new(effects: [Clip.new(window)])))[1, 6]
  end

  def test_words_and_images_cant_be_windows = [Words.new(text: "a", font: MENLO, x: 0.0, y: 0.0), Image.new(png: "".b, x: 0.0, y: 0.0, width: 1.0, height: 1.0)].each do |window|
    assert_raises(ArgumentError) { draw(Group.new(pictures: [], look: Look.new(effects: [Clip.new(window)]))) }
  end

  private def camera = @camera ||= Rostrum::CoreGraphics::Camera.new(step: @step)

  private def shoot(*pictures, &frame)
    Rostrum::CoreGraphics::Camera.new(step: @step).shoot(STAGE, pictures, &frame || proc {})
    @step
  end

  # Each call, without the bitmap's context.
  private def calls(calls) = calls.map { |call| call.reject { it == :CGBitmapContextCreate } }

  # The calls that drew +picture+: after the backdrop, before the frame is read.
  private def draw(picture) = calls(shoot(picture).calls).drop_while { it != [:CGContextDrawPath, 0] }.drop(1)[0...-2]

  # Of +calls+, those to a context's functions.
  private def context(calls) = calls.select { it.first.start_with?("CGContext") }.drop_while { it != [:CGContextSaveGState] }

  private def descriptor = @step.named(:CTFontDescriptorCreateWithAttributes).first.last
end
