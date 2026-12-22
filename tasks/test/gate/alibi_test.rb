# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "tmpdir"
require "gate/alibi"
require "gate/git_hook"

class AlibiTest < Minitest::Test
  # A program that passes only in the folder it is given, with no Git variable.
  PROGRAM = <<~RUBY
    git = %w[GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE].select { ENV.key?(it) }
    exit(git.empty? && File.basename(Dir.pwd) == "root")
  RUBY

  def test_runs_with_none_of_the_variables_that_git_sets_for_a_hook = in_root { |root| assert Gate::Alibi.new(root, command: [Gem.ruby, "check.rb"]).run }

  def test_fails_when_the_program_fails = in_root { |root| refute Gate::Alibi.new(root, command: %w[false]).run }

  def test_fails_when_there_is_no_such_program = in_root { |root| refute Gate::Alibi.new(root, command: %w[no-such-program-here]).run }

  private def in_root
    Dir.mktmpdir("rostrum-alibi-") do |folder|
      root = File.join(folder, "root")
      Dir.mkdir(root)
      File.write(File.join(root, "check.rb"), PROGRAM)
      with_git_variables { yield root }
    end
  end

  private def with_git_variables
    saved = Gate::GitHook::VARIABLES.keys.to_h { [it, ENV.fetch(it, nil)] }
    Gate::GitHook::VARIABLES.each_key { ENV[it] = "/elsewhere" }
    yield
  ensure
    saved.each { |name, value| ENV[name] = value }
  end
end
