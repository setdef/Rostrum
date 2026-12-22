# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "bundler"

# Galley, DopeSheet, and Foley aren't on RubyGems.org, so the Gemfile takes each
# from GitHub, for the check that reads Galley's signatures and for films that
# use DopeSheet and Foley. A gem of the
# repository that listed one would hand every program that uses the gem a
# dependency that no server serves, and a Gemfile that put one in no group
# would install it for programs that run the gems.
class GemfileTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  SIBLINGS = %w[galley dope_sheet foley].freeze

  def test_no_gem_of_the_repository_depends_on_a_sibling_when_it_runs = Dir.glob("gems/*/*.gemspec", base: ROOT).each do |gemspec|
    names = Gem::Specification.load(File.join(ROOT, gemspec)).runtime_dependencies.map(&:name)

    assert_empty names & SIBLINGS, gemspec
  end

  def test_each_sibling_is_a_dependency_of_the_checks_alone
    groups = Bundler::Definition.build(File.join(ROOT, "Gemfile"), File.join(ROOT, "Gemfile.lock"), nil).dependencies.to_h { [it.name, it.groups] }

    assert_equal SIBLINGS.to_h { [it, [:check]] }, groups.slice(*SIBLINGS)
  end
end
