# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "yaml"

# RuboCop reads every rule from a file in this repository, so the gate needs
# no network, and no rule changes without a commit here.
class RubocopTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  def test_every_file_that_rubocop_reads_its_rules_from_is_in_the_repository
    paths = inherited(".rubocop.yml")

    refute_empty paths
    paths.each do |path|
      refute_match %r{\A[a-z]+://}i, path, "RuboCop asks the network for #{path}"
      assert_path_exists File.join(ROOT, path)
    end
  end

  # The files a settings file inherits from, and the files they inherit from.
  private def inherited(path)
    file = File.join(ROOT, path)
    return [] if path.match?(%r{\A[a-z]+://}i) || !File.exist?(file)

    parents = Array(YAML.safe_load_file(file)["inherit_from"])
    parents + parents.flat_map { inherited(it) }
  end
end
