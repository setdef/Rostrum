# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "fileutils"
require "tmpdir"
require "gate/package"

class DependenciesTest < Minitest::Test
  def test_a_gem_is_named_for_its_gemspec = in_folder do |root|
    write(root, "gems/lota/rostrum-lota.gemspec")

    assert_equal "rostrum-lota", Gate::Dependencies.gem(package(root, "lota"))
  end

  def test_the_tooling_is_no_gem = in_folder { |root| assert_nil Gate::Dependencies.gem(Gate::Package.new(root:, path: "tasks")) }

  def test_the_libraries_are_those_the_manifest_lists_in_order = in_folder do |root|
    manifest(root, "lota", "json", "open3")

    assert_equal %w[json open3], dependencies(root, "lota").libraries
  end

  def test_a_package_without_a_manifest_has_no_libraries = in_folder { |root| assert_empty dependencies(root, "lota").libraries }

  def test_a_gem_of_the_repository_that_the_manifest_lists_is_no_library = in_folder do |root|
    write(root, "gems/lota/rostrum-lota.gemspec", "gems/rostrum/rostrum.gemspec")
    manifest(root, "rostrum", "rostrum-lota", "open3")

    assert_equal %w[open3], dependencies(root, "rostrum").libraries
  end

  def test_the_signatures_are_the_packages_then_those_of_the_gems_it_lists_and_they_list_each_once = in_folder do |root|
    write(root, "gems/core_graphics/rostrum-core_graphics.gemspec", "gems/lota/rostrum-lota.gemspec", "gems/rostrum/rostrum.gemspec", "gems/asobi/rostrum-asobi.gemspec")
    manifest(root, "rostrum", "rostrum-core_graphics", "rostrum-lota")
    manifest(root, "asobi", "rostrum", "rostrum-lota", "json")

    assert_equal %w[gems/asobi/sig gems/rostrum/sig gems/core_graphics/sig gems/lota/sig], dependencies(root, "asobi").signatures
  end

  def test_a_package_without_a_manifest_has_its_own_signatures_alone = in_folder { |root| assert_equal ["gems/lota/sig"], dependencies(root, "lota").signatures }

  private def package(root, name) = Gate::Package.new(root:, path: "gems/#{name}")

  private def dependencies(root, name) = package(root, name).dependencies

  private def manifest(root, name, *libraries)
    write(root, "gems/#{name}/sig/manifest.yaml")
    File.write(File.join(root, "gems/#{name}/sig/manifest.yaml"), "dependencies:\n#{libraries.map { "  - name: #{it}\n" }.join}")
  end

  private def write(root, *paths)
    paths.each do |path|
      FileUtils.mkdir_p(File.dirname(File.join(root, path)))
      File.write(File.join(root, path), "")
    end
  end

  private def in_folder(&) = Dir.mktmpdir("rostrum-dependencies-", &)
end
