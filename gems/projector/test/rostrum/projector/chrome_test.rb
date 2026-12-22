# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class ChromeTest < Minitest::Test
  include Projection

  def test_runs_the_chrome_its_given = assert_equal ["/opt/chrome"], command("/opt/chrome", "x86_64-linux", "/missing")

  def test_runs_chrome_from_its_standard_place_on_a_mac = Dir.mktmpdir do |folder|
    standard = File.join(folder, "Google Chrome").tap { File.write(it, "") }

    assert_equal [standard], command(nil, "arm64-darwin25", standard)
  end

  def test_asks_for_chrome_when_a_mac_has_none_in_its_standard_place = assert_includes refusal("arm64-darwin25").message, "Give its path with --chrome PATH."

  def test_asks_for_chrome_on_any_other_system = Dir.mktmpdir do |folder|
    standard = File.join(folder, "Google Chrome").tap { File.write(it, "") }

    assert_raises(Rostrum::Projector::Refusal) { command(nil, "x86_64-linux", standard) }
  end

  def test_the_asobi_camera_runs_the_chrome_its_given = assert_equal ["/opt/chrome"], Rostrum::Projector::Cameras.new({}).lineup("/opt/chrome").camera("asobi").instance_variable_get(:@chrome)

  private def command(given, platform, standard) = Rostrum::Projector::Chrome.command(given, platform:, standard:)

  private def refusal(platform) = assert_raises(Rostrum::Projector::Refusal) { command(nil, platform, "/missing/Google Chrome") }
end
