# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "bundler"
require "tmpdir"
require_relative "git_hook"

module Gate
  class Staged
    def initialize(root, command: %w[bundle exec rake])
      @root = root
      @command = command
    end

    # The files are checked out of the index that Git names in the
    # environment, which in a hook is the one the commit will be made from,
    # whatever the commit's options select to stage. Git, Bundler, and the
    # command then run as if by hand, in a folder that holds only those files.
    def run = Dir.mktmpdir("rostrum-staged-") { checked_out(it) && command(it) }

    private def checked_out(folder) = git(["checkout-index", "--all", "--prefix=#{folder}/"], env: {}, chdir: @root) && git(%w[init --quiet], chdir: folder) && git(%w[add --all], chdir: folder)

    private def command(folder) = Bundler.with_unbundled_env { system(GitHook::VARIABLES, *@command, chdir: folder) } == true

    private def git(args, chdir:, env: GitHook::VARIABLES) = system(env, "git", *args, chdir:) == true
  end
end
