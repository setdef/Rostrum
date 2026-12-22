# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require "test_helper"

class AsobiFontTagsTest < Minitest::Test
  def test_svg_writes_a_weight_and_a_spacing_as_attributes
    assert_match(/<text font-weight="700" .*font-family="system-ui"/, text("a", font: "system-ui", weight: :bold).to_svg)
    assert_match(/<text font-weight="300" .*font-family="sans-serif"/, text("a", weight: 300).to_svg)
    assert_match(/<text letter-spacing="-0.5" /, text("a", spacing: -0.5).to_svg)
    assert_match(/<text font-weight="700" letter-spacing="2" .*font-family="Menlo"/, text("a", font: "Menlo", weight: :bold, spacing: 2).to_svg)
  end

  def test_the_tags_ride_in_the_fonts_names = assert_equal [["asobi-spacing-0.75", "asobi-weight-700", "system-ui"]], Asobi::Reel.of(text("a", font: "system-ui", weight: :bold, spacing: 0.75))["fonts"]

  def test_text_without_a_weight_or_a_spacing_is_unchanged
    refute_match(/font-weight|letter-spacing/, text("a").to_svg)
    assert_equal [["Menlo"]], Asobi::Reel.of(text("a", font: "Menlo"))["fonts"]
  end

  def test_a_weight_out_of_range_is_explained = [:heavy, 0, 1001, 1.5].each { |weight| assert_match(/1 to 1000/, assert_raises(ArgumentError) { text("a", weight:) }.message) }

  def test_spacing_that_isnt_a_number_is_explained = assert_raises(TypeError) { text("a", spacing: "wide") }

  def test_the_player_reads_the_tags
    js = Asobi::Reel.inline_js(Asobi::Reel::PAINTER.last)

    assert_includes js, "p.weights[sh[3]]"
    assert_includes js, "p.spacings[sh[3]]"
  end
end
