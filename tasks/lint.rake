# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "rubocop/rake_task"
require_relative "lib/gate/alibi"

desc "Lint the shell scripts under bin/"
task :shellcheck do
  scripts = Dir["bin/*"].select { File.open(it, &:readline).match?(/\A#!.*\b(ba)?sh\b/) }
  sh "shellcheck", *scripts
end

namespace :reuse do
  desc "Run the REUSE tool to confirm that every file states its copyright and license"
  task :lint do
    sh "reuse", "lint"
  end
end

# A cop that raises RuboCop::Warning, as one with a setting it can't read
# does, stops checking that code, and RuboCop counts it only as a warning and
# exits 0. --raise-cop-error makes that, and every other error inside a cop,
# end the run with status 2.
#
# RuboCop reads every file under the project's folder, ignored ones too. The
# task passes RuboCop the files git lists, tracked or not ignored, and
# --only-recognized-file-types keeps those RuboCop reads as Ruby.
RuboCop::RakeTask.new do |task|
  task.options = %w[--raise-cop-error --only-recognized-file-types]
  task.patterns = IO.popen(%w[git ls-files -z --cached --others --exclude-standard], &:read).split("\0")
end

# CrossLint lists the project's files with git, as RuboCop's task does, and
# fetches the shared plugins that .config/crosslint/config.kdl lists into a
# cache of the user's, outside the repository, the first time it needs them.
desc "Fail when a rule of .config/crosslint/config.kdl, such as a link in the Markdown leading nowhere, is broken"
task :crosslint do
  sh "crosslint", "check"
end

# Each file in .config/alibi/ bans one way to switch a check off, and holds an
# alibi for each place the project keeps; alibi fails at a place without one.
desc "Fail at each place in .config/alibi/'s bans that has no alibi"
task :alibi do
  abort "alibi failed" unless Gate::Alibi.new(File.expand_path("..", __dir__)).run
end
