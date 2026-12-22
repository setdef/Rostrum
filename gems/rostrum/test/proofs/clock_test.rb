# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "digest"
require "json"
require "test_helper"

# Three short films' own code asked for their pictures at the times that
# clock.json records, 60 a second, as the SHA-256 of the times as
# doubles. A film on Rostrum asks at the same times, to the last bit.
class ClockTest < Minitest::Test
  include Rostrum

  RECORDED = JSON.parse(File.read(File.join(__dir__, "clock.json")))
  STAGE = Stage.new(1920, 1080, Color::BLACK)

  RECORDED.each do |name, recorded|
    film = Film.new(seconds: recorded.fetch("seconds"), stage: STAGE, scene: nil)

    define_method(:"test_#{name.tr(' ', '_')}_asks_for_its_pictures_at_the_same_times") do
      assert_equal [recorded.fetch("frames"), recorded.fetch("times")], [film.count, Digest::SHA256.hexdigest(film.times.to_a.pack("E*"))]
    end
  end
end
