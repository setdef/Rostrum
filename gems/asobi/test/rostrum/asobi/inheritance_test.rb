# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class InheritanceTest < Minitest::Test
  include Rostrum::Asobi

  def test_windows_hands_over_handles_and_any_other_system_descriptors = assert_equal [Inheritance::Handles, Inheritance::Descriptors], Inheritance::WAYS.values_at(true, false)

  def test_descriptors_are_three_and_four_with_no_switch = with_pipes do |commands, answers|
    descriptors = Inheritance::Descriptors.new(commands, answers)

    assert_equal [[], { 3 => commands, 4 => answers }], [descriptors.switches, descriptors.wiring]
  end

  # abs, which every C library has, gives a descriptor back as its number.
  def test_handles_go_by_the_numbers_that_the_c_library_gives = with_pipes do |commands, answers|
    handles = Inheritance::Handles.new(commands:, answers:, library: Gem.win_platform? ? "ucrtbase.dll" : nil, function: "abs")

    assert_equal ["--remote-debugging-io-pipes=#{commands.fileno},#{answers.fileno}"], handles.switches
  end

  def test_handles_are_inherited = with_pipes do |*pipes|
    assert_equal({ close_others: false }, Inheritance::Handles.new(*pipes).wiring)
    assert_equal [false, false], pipes.map(&:close_on_exec?)
  end

  private def with_pipes
    pipes = IO.pipe
    yield(*pipes)
  ensure
    pipes&.each(&:close)
  end
end
