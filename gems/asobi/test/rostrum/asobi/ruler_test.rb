# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "json"
require "test_helper"

# What the camera measures, through the stand-in for Chrome, which answers a
# page's measurements with the same few numbers however it is asked.
class RulerTest < Minitest::Test
  include Rostrum

  CHROME = File.expand_path("../../stand_in/chrome.rb", __dir__)
  MENLO = Font.new(family: "Menlo", size: 46.0)

  def test_a_fonts_metrics_are_what_chrome_measured_on_the_page = in_folder { assert_equal Metrics.new(ascent: 9.0, descent: 2.0, cap_height: 6.5), camera(it).metrics(MENLO) }

  def test_the_width_of_text_is_what_chrome_measured_on_the_page = in_folder { assert_in_delta 30.0, camera(it).width("rake test", MENLO) }

  def test_chrome_is_started_once_for_every_font_and_text = in_folder do |folder|
    ruler = camera(folder)
    [MENLO, MENLO.with(weight: 700), MENLO.with(size: 20.0)].each { ruler.metrics(it) }
    ruler.width("rake test", MENLO)

    assert_equal 1, starts(folder)
  end

  def test_a_font_is_measured_once_however_often_it_is_asked_and_whatever_the_spacing = in_folder do |folder|
    ruler = camera(folder)
    [MENLO, MENLO.with(spacing: 2.0), MENLO].each { ruler.metrics(it) }

    assert_equal 1, pages(folder)
  end

  def test_the_width_of_the_text_a_fonts_metrics_were_measured_with_is_known = in_folder do |folder|
    ruler = camera(folder)
    ruler.metrics(MENLO)
    ruler.width("0", MENLO)

    assert_equal 1, pages(folder)
  end

  def test_a_width_is_measured_once = in_folder do |folder|
    ruler = camera(folder)
    2.times { ruler.width("rake test", MENLO) }

    assert_equal 1, pages(folder)
  end

  def test_another_weight_and_other_text_are_measured_on_the_same_chrome = in_folder do |folder|
    ruler = camera(folder)
    ruler.metrics(MENLO)
    ruler.metrics(MENLO.with(weight: 700))
    ruler.width("$", MENLO)

    assert_equal 3, pages(folder)
  end

  def test_chrome_is_still_running_when_the_camera_answers = in_folder do |folder|
    camera(folder).metrics(MENLO)

    refute_includes File.readlines(File.join(folder, "chrome.log")).map { JSON.parse(it) }, "exited"
  end

  def test_chrome_ends_with_the_ruby_process = in_folder do |folder|
    log = File.join(folder, "chrome.log")
    script = "require 'rostrum/asobi'; Rostrum::Asobi::Camera.new(chrome: [Gem.ruby, #{CHROME.inspect}, #{log.inspect}]).metrics(Rostrum::Font.new(family: 'Menlo', size: 9.0))"

    assert system({ "RUBYLIB" => $LOAD_PATH.join(File::PATH_SEPARATOR) }, Gem.ruby, "-e", script)
    assert_equal "exited", File.readlines(log).last.then { JSON.parse(it) }
  end

  def test_chrome_finished_is_gone_with_its_profile_and_finishing_again_does_nothing = in_folder do |folder|
    log = File.join(folder, "chrome.log")
    chrome = Rostrum::Asobi::Chrome.start([Gem.ruby, CHROME, log])
    chrome.finish
    chrome.finish
    switches = File.readlines(log).map { JSON.parse(it) }.first

    assert_equal ["exited"], File.readlines(log).map { JSON.parse(it) }.grep(String)
    refute File.exist?(switches.grep(/\A--user-data-dir=/).first.delete_prefix("--user-data-dir="))
  end

  def test_the_page_is_asked_for_what_it_measured = in_folder do |folder|
    camera(folder).metrics(MENLO)
    asked = File.readlines(File.join(folder, "chrome.log")).filter_map { JSON.parse(it) }.grep(Hash).select { it["method"] == "Runtime.evaluate" }

    assert_equal [{ "expression" => "window.measured", "returnByValue" => true }], asked.map { it["params"] }
  end

  private def camera(folder) = Rostrum::Asobi::Camera.new(chrome: [Gem.ruby, CHROME, File.join(folder, "chrome.log")])

  # How many pages Chrome was asked to measure.
  private def pages(folder) = File.readlines(File.join(folder, "chrome.log")).map { JSON.parse(it) }.grep(Hash).count { it["method"] == "Page.navigate" }

  # How many times Chrome started: each start notes its arguments first.
  private def starts(folder) = File.readlines(File.join(folder, "chrome.log")).count { JSON.parse(it).is_a?(Array) }

  private def in_folder(&) = Dir.mktmpdir("rostrum-asobi-", &)
end

class SpecimenTest < Minitest::Test
  include Rostrum

  FONT = Font.new(family: "Menlo", size: 46.0, weight: 700, spacing: 2.0)

  def specimen = Rostrum::Asobi::Specimen.new(FONT, "0")

  def test_the_reel_has_the_text_in_the_font_for_asobis_player = assert_equal [["text", "0", 46, 0, "center", 0, 0]], specimen.reel.fetch("shapes").then { [it.first.first(7)] }

  def test_the_reel_names_the_weight_and_the_spacing_in_the_font = assert_equal [["asobi-spacing-2", "asobi-weight-700", "Menlo"]], specimen.reel.fetch("fonts")

  def test_the_page_brings_the_painter_that_measures_the_text_as_it_draws = assert_includes specimen.html, "AsobiPaint = "

  def test_the_page_keeps_what_the_painter_measured = assert_includes specimen.html, "window.measured = (() => {"

  def test_a_saved_page_is_the_page = specimen.saved { assert_equal specimen.html, File.read(it) }
end
