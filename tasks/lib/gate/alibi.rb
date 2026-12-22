# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "git_hook"

module Gate
  class Alibi
    def initialize(root, command: %w[alibi])
      @root = root
      @command = command
    end

    def run = system(GitHook::VARIABLES, *@command, chdir: @root) == true
  end
end
