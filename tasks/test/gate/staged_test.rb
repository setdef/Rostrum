# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "json"
require "tmpdir"
require "gate/git_hook"
require "gate/staged"

class StagedTest < Minitest::Test
  # A program that writes what it finds in its folder to the file it is given:
  # the folder's name, the files that Git lists there, the content of a.txt if there is one,
  # and the variables that would point it at another repository or bundle.
  REPORT = <<~RUBY
    require "json"
    found = [Dir.pwd, `git ls-files`.split, (File.read("a.txt") if File.exist?("a.txt")), ENV.keys.grep(/\\AGIT_(DIR|WORK_TREE|INDEX_FILE)\\z|\\ABUNDLE_GEMFILE\\z/)]
    File.write(ARGV.fetch(0), JSON.generate(found))
  RUBY

  def test_runs_the_command_over_the_staged_files_and_no_others = in_repository do |root, report|
    assert check(root, report)
    _, listed, = found(report)

    assert_equal %w[a.txt], listed
  end

  def test_runs_the_command_over_the_staged_content_of_a_file = in_repository do |root, report|
    check(root, report)

    assert_equal "staged\n", found(report)[2]
  end

  def test_runs_the_command_in_a_folder_that_is_not_the_working_copy = in_repository do |root, report|
    check(root, report)

    assert_match(/\Arostrum-staged-/, File.basename(found(report)[0]))
  end

  def test_runs_the_command_in_the_systems_temporary_folder = in_repository do |root, report|
    check(root, report)

    assert_equal File.realpath(Dir.tmpdir), File.realpath(File.dirname(found(report)[0]))
  end

  def test_removes_the_folder_once_the_command_ends = in_repository do |root, report|
    check(root, report)

    refute File.exist?(found(report)[0])
  end

  def test_runs_the_command_with_none_of_the_variables_that_point_it_elsewhere = in_repository do |root, report|
    with_variables("GIT_INDEX_FILE" => File.join(root, ".git", "index"), "BUNDLE_GEMFILE" => File.join(root, "Gemfile")) { check(root, report) }

    assert_empty found(report)[3]
  end

  def test_reads_the_files_from_the_index_that_git_names_for_a_hook = in_repository do |root, report|
    other = File.join(root, ".git", "other-index")
    git(root, { "GIT_INDEX_FILE" => other }, "read-tree", "--empty")
    git(root, { "GIT_INDEX_FILE" => other }, "update-index", "--add", "--cacheinfo", "100644,#{git(root, {}, 'hash-object', '-w', 'a.txt').strip},only.txt")
    with_variables("GIT_INDEX_FILE" => other) { check(root, report) }

    assert_equal %w[only.txt], found(report)[1]
  end

  def test_fails_when_the_command_fails = in_repository { |root, _| refute Gate::Staged.new(root, command: %w[false]).run }

  def test_fails_when_there_is_no_such_command = in_repository { |root, _| refute Gate::Staged.new(root, command: %w[no-such-command-here]).run }

  def test_fails_when_the_files_cannot_be_read = Dir.mktmpdir("rostrum-staged-") { |root| refute Gate::Staged.new(root, command: %w[true]).run }

  private def check(root, report) = Gate::Staged.new(root, command: [Gem.ruby, "-e", REPORT, report]).run

  private def found(report) = JSON.parse(File.read(report))

  private def in_repository
    Dir.mktmpdir("rostrum-staged-") do |folder|
      root = File.join(folder, "root")
      Dir.mkdir(root)
      git(root, {}, "init", "--quiet")
      File.write(File.join(root, "a.txt"), "staged\n")
      File.write(File.join(root, "b.txt"), "untracked\n")
      git(root, {}, "add", "a.txt")
      File.write(File.join(root, "a.txt"), "changed after staging\n")
      yield root, File.join(folder, "report")
    end
  end

  private def git(root, env, *args) = IO.popen(Gate::GitHook::VARIABLES.merge(env), ["git", *args], chdir: root, &:read)

  private def with_variables(variables)
    saved = variables.keys.to_h { [it, ENV.fetch(it, nil)] }
    variables.each { |name, value| ENV[name] = value }
    yield
  ensure
    saved.each { |name, value| ENV[name] = value }
  end
end
