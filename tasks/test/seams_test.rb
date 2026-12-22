# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "fileutils"
require "open3"
require "tmpdir"
require "gate/package"

# No gem lists Galley, so no gem's own Steep target sees the seam between
# Rostrum's metrics and the Type that Galley takes them in. The seams
# target of tasks/seams/Steepfile loads their signatures together and checks the
# seam. Each test breaks the seam in a copy of the signatures and expects Steep
# to report it.
class SeamsTest < Minitest::Test
  parallelize_me!

  ROOT = File.expand_path("../..", __dir__)

  def test_the_unbroken_seam_passes = assert_equal [0, ""], check

  def test_metrics_that_stop_answering_a_keyword_galley_takes_fail = assert_fails("gems/rostrum/sig/rostrum/metrics.rbs", "descent: Float, cap_height: Float }", "descent: Float }")

  def test_metrics_that_name_a_keyword_otherwise_than_galley_takes_fail = assert_fails("gems/rostrum/sig/rostrum/metrics.rbs", "descent: Float, cap_height: Float }", "descent: Float, capital_height: Float }")

  def test_galley_taking_one_more_keyword_fails_metrics = assert_fails("galley/sig/galley/type.rbs", "def self.new: (ascent: Float, descent: Float, cap_height: Float)", "def self.new: (ascent: Float, descent: Float, cap_height: Float, x_height: Float)")

  def test_rostrum_doesnt_list_galley_as_a_dependency
    listed = Gate::Package.new(root: ROOT, path: "gems/rostrum").dependencies.libraries

    refute_includes listed, "galley"
  end

  private def assert_fails(path, from, to)
    Dir.mktmpdir("rostrum-seams-") do |copy|
      copy_to(copy)
      broken = File.join(copy, path)
      source = File.read(broken)
      assert_includes source, from, "#{path} no longer holds the text this test breaks"
      File.write(broken, source.sub(from, to))
      status, output = check(copy, "GALLEY_SIG" => File.join(copy, "galley", "sig"))
      assert_equal 1, status, output
    end
  end

  private def copy_to(copy)
    FileUtils.mkdir_p(File.join(copy, "tasks", "lib"))
    FileUtils.mkdir_p(File.join(copy, "galley"))
    FileUtils.cp_r(File.join(Gem.loaded_specs.fetch("galley").full_gem_path, "sig"), File.join(copy, "galley"))
    FileUtils.cp_r(File.join(ROOT, "tasks", "seams"), File.join(copy, "tasks"))
    FileUtils.cp_r(File.join(ROOT, "tasks", "lib", "gate"), File.join(copy, "tasks", "lib"))
    FileUtils.mkdir_p(File.join(copy, "gems", "rostrum"))
    FileUtils.cp_r(File.join(ROOT, "gems", "rostrum", "sig"), File.join(copy, "gems", "rostrum"))
    FileUtils.cp(File.join(ROOT, "gems", "rostrum", "rostrum.gemspec"), File.join(copy, "gems", "rostrum"))
  end

  private def check(base = ROOT, variables = {})
    output, status = Open3.capture2e(variables, Gem.ruby, "-S", "steep", "check", "--steepfile=#{File.join(base, 'tasks', 'seams', 'Steepfile')}")
    [status.exitstatus, status.success? ? "" : output]
  end
end
