# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "json"
require "test_helper"

class CameraTest < Minitest::Test
  include Rostrum

  STAGE = Stage.new(4, 2, Color.new(18, 16, 13))
  CHROME = File.expand_path("../../stand_in/chrome.rb", __dir__)

  def test_each_picture_comes_back_as_a_png_frame_of_the_stage = in_folder do |folder|
    frames = shoot(folder, 3)

    assert_equal [[4, 2, :png, "PNG 2"], [4, 2, :png, "PNG 3"], [4, 2, :png, "PNG 4"]], frames.map { it.to_h.values }
  end

  def test_chrome_runs_headless_over_a_pipe_in_srgb = in_folder do |folder|
    shoot(folder, 1)
    switches = notes(folder).first

    assert_equal [*Rostrum::Asobi::Chrome::SWITCHES, "about:blank"], switches.reject { it.start_with?("--user-data-dir=", "--remote-debugging-io-pipes=") }
  end

  def test_a_tab_of_the_stages_size_loads_the_page_waits_and_draws_frame_by_frame = in_folder do |folder|
    shoot(folder, 2)
    methods = notes(folder).drop(1).map { it.fetch("method") }

    assert_equal %w[Target.createTarget Target.attachToTarget Emulation.setDeviceMetricsOverride Page.enable Page.addScriptToEvaluateOnNewDocument Page.navigate Runtime.evaluate] +
      (%w[Runtime.evaluate Page.captureScreenshot] * 3), methods
  end

  def test_frame_after_frame_the_clock_moves_a_sixtieth_of_a_second = in_folder do |folder|
    shoot(folder, 2)
    draws = notes(folder).drop(1).filter_map { it.dig("params", "expression") }.grep(/drawAt/)

    assert_equal ["window.drawAt(1.0)", "window.drawAt(1.0)", "window.drawAt(17.666666666666668)"], draws
  end

  def test_a_chrome_that_stops_answering_fails_the_shot = in_folder do |folder|
    camera = Rostrum::Asobi::Camera.new(chrome: [Gem.ruby, CHROME, File.join(folder, "broken.log")])

    assert_raises(IOError) { camera.shoot(STAGE, [Rect.new(0.0, 0.0, 1.0, 1.0)]) { nil } }
  end

  private def shoot(folder, count)
    camera = Rostrum::Asobi::Camera.new(chrome: [Gem.ruby, CHROME, File.join(folder, "chrome.log")])
    [].tap { |frames| camera.shoot(STAGE, Array.new(count) { Rect.new(it.to_f, 0.0, 1.0, 1.0) }) { frames << it } }
  end

  private def notes(folder) = File.readlines(File.join(folder, "chrome.log")).map { JSON.parse(it) }.reject { it == "exited" }

  private def in_folder(&) = Dir.mktmpdir("rostrum-asobi-", &)
end

class PageTest < Minitest::Test
  include Rostrum

  STAGE = Stage.new(1920, 1080, Color.new(18, 16, 13))

  def page(count) = Rostrum::Asobi::Page.new(STAGE, Array.new(count) { Rostrum::Asobi::Writer.art(Rect.new(it.to_f, 0.0, 10.0, 10.0)) })

  def test_a_page_holds_a_frame_for_each_picture_at_sixty_a_second = assert_equal [3, 60], page(3).reel.then { [it.dig("frames", 0).size, it.fetch("fps")] }

  def test_the_page_is_the_stage_in_its_color = assert_equal [[-960, -540, 1920, 1080], [18, 16, 13, 1]], page(2).reel.values_at("view", "background")

  def test_a_still_page_holds_its_one_picture_as_one_frame = assert_equal 1, page(1).reel.dig("frames", 0).size

  def test_a_page_asobi_would_shorten_is_refused = assert_raises(ArgumentError) { page(::Asobi::Canvas::MAX_FRAMES + 1).reel }

  def test_the_page_is_asobis_player_with_the_reel = assert_includes page(2).html, "<!doctype html>"
end
