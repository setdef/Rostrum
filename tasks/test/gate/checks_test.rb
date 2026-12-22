# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"
require "gate/checks"

class ChecksTest < Minitest::Test
  # A check that prints its name and passes, or fails when its name starts
  # with "failing".
  CHECK = -> (name) { [Gem.ruby, "-e", "print ARGV[0]; exit !ARGV[0].start_with?('failing')", name] }

  def test_names_the_checks_that_failed
    failed = Gate::Checks.new(%w[failing-one passing failing-two], command: CHECK).run(StringIO.new)

    assert_equal %w[failing-one failing-two], failed
  end

  def test_names_none_when_every_check_passes = assert_empty Gate::Checks.new(%w[one two], command: CHECK).run(StringIO.new)

  def test_prints_each_check_whole_in_the_order_given
    out = StringIO.new
    Gate::Checks.new(%w[slow fast], command: -> (name) { [Gem.ruby, "-e", "sleep #{(name == 'slow') ? 0.2 : 0}; print '#{name}'"] }).run(out)

    assert_equal "rake slow\nslow\nrake fast\nfast\n", out.string
  end

  def test_runs_each_check_in_a_rake_of_its_own
    out = StringIO.new
    Gate::Checks.new(%w[--version]).run(out)

    assert_match(/\Arake --version\nrake, version \d/, out.string)
  end
end
