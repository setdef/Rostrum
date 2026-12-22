# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class PaintsTest < Minitest::Test
  include Rostrum

  Paints = Rostrum::Asobi::Paints

  def test_a_css_color_is_its_red_green_blue_and_alpha = assert_equal Color.new(196, 161, 255, 0.5), Paints.read("rgba(196, 161, 255, 0.5)")

  def test_none_is_no_paint = assert_equal :none, Paints.read("none")

  def test_a_color_goes_back_as_css_that_asobi_reads_alike = assert_equal [196, 161, 255, 0.5], ::Asobi::Canvas.rgba(Paints.write(Color.new(196, 161, 255, 0.5)))

  def test_a_shadow_of_no_color_is_refused = assert_raises(Rostrum::Asobi::Unsupported) { Paints.shade("none") }

  def test_no_paint_goes_back_as_none = assert_equal "none", Paints.write(:none)
end

class FontNamesTest < Minitest::Test
  include Rostrum

  FontNames = Rostrum::Asobi::FontNames

  def test_a_font_goes_to_asobi_with_its_tags = assert_equal "asobi-spacing-0.75, asobi-weight-700, system-ui", FontNames.of(Font.new(family: "system-ui", size: 26.5, weight: 700, spacing: 0.75)).to_s

  def test_a_regular_unspaced_font_goes_to_asobi_by_its_family_alone = assert_equal "Menlo", FontNames.of(Font.new(family: "Menlo", size: 46.0)).to_s

  def test_asobi_font_names_come_back_as_the_font = assert_equal Font.new(family: "Avenir Next", size: 84.0, weight: 600, spacing: 0.0), FontNames.new("asobi-weight-600, Avenir Next").font(84.0)
end
