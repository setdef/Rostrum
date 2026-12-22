# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "lib/gate/checks"
require_relative "lib/gate/staged"

# The checks of the gate, which runs before every commit, so it stays about a
# minute long. Each reads the tree and writes only what no other check reads,
# so they can run in any order, and at once. Each package's tests are a separate
# check, so the packages' suites run at once too.
GATE = [*PACKAGES.map { "test:#{it.name}" }, "rubocop", "flog", "flay", "reek", "rubycritic", "steep", "seams", "rbs:validate", *PACKAGES.map { "docs:#{it.name}" }, "shellcheck", "reuse:lint", "alibi", "crosslint"].freeze

desc "Run every check of the gate at once, and fail when any fails"
task :gate do
  # Each check runs in a separate rake process, and the gate prints that rake's
  # output whole once it ends, in the order of GATE. Rake's multitask runs
  # checks in threads of one process, whose output interleaves line by line.
  failed = Gate::Checks.new(GATE).run($stdout)
  abort "The gate failed: #{failed.join(', ')}" unless failed.empty?
end

# The pre-commit hook runs this task, so that a commit is checked as it will be
# committed: pre-commit sets aside the unstaged changes to tracked files, but
# leaves untracked files where they are, and the gate would read them.
desc "Run the gate over the files the commit will hold, never the untracked or unstaged ones"
task :staged do
  abort "The gate failed over the staged files" unless Gate::Staged.new(Dir.pwd).run
end
