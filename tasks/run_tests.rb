# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# Runs one package's tests, under the coverage rules that hold for every
# package: `ruby tasks/run_tests.rb FOLDER TEST_FILE...` (Gate::Package#test_command).
# It is no file of a package's lib/, since SimpleCov can't count the lines of a
# file loaded before it starts.

# Minitest's -W turns a Ruby warning into a failure, but only once the tests
# run. Loading this first makes a warning raised while loading anything below
# (SimpleCov's deprecation notices included) fail the run too.
require "minitest"
require "minitest/error_on_warning"
require "fileutils"
require "tmpdir"

package, *tests = ARGV
# Minitest reads its options from ARGV when the tests run.
ARGV.clear

# SimpleCov writes its results outside the repository, as every check of the
# gate does, so that no check finds another's files half written, as the REUSE
# tool would.
results = Dir.mktmpdir("rostrum-coverage-")
at_exit { FileUtils.remove_entry(results) }

require "simplecov"
SimpleCov.start do
  # SimpleCov counts only the files under its root, so a package's coverage
  # counts only its files, whatever else its tests load.
  root File.expand_path(package.to_s)
  coverage_dir results
  # Each run is one process, so there is nothing to merge, and a result left
  # in coverage/ by an earlier run would otherwise only raise a warning about
  # its age, which fails the run.
  merging false
  # SimpleCov counts each file under lib/, and counts one that no test loads
  # as one with no line run.
  cover "lib/**/*.rb"
  coverage :line do
    minimum 100, per: :file
  end
  coverage :branch do
    minimum 100, per: :file
  end
  # The line of an endless method runs when Ruby defines the method, so line
  # coverage counts a method that no test calls as covered.
  coverage :method do
    minimum 100, per: :file
  end
end

require "minitest/autorun"
tests.each { require File.expand_path(it) }
