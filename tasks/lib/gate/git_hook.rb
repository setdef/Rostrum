# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Gate
  module GitHook
    # Alibi 0.5.3, run by a hook in a linked worktree, finds no project files
    # when Git has set GIT_DIR (to the worktree's folder under .git/worktrees/)
    # and GIT_WORK_TREE is unset or relative; each alibi file then fails with
    # a glob that "matches no file in the project".
    VARIABLES = %w[GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE].to_h { [it, nil] }.freeze
  end
end
