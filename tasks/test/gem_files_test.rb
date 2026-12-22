# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "json"
require "open3"

# Whoever receives a built gem receives only the files its gemspec lists, so
# each gem has to hold its changelog and the text of every license its files
# are under. A gemspec lists files of its gem's folder alone, so each gem keeps
# a copy of the AGPL, which has to stay the text in LICENSES/.
class GemFilesTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  AGPL = "AGPL-3.0-or-later"

  # A gemspec lists its files relative to the current folder, and RubyGems
  # keeps each gemspec it has loaded, so each loads in a separate Ruby.
  LISTING = 'require "json"; Gem::Specification.load(ARGV.first).then { puts JSON.generate([it.files, it.licenses]) }'

  Dir.glob("gems/*/*.gemspec", base: ROOT).each do |gemspec|
    folder = File.join(ROOT, File.dirname(gemspec))
    name = File.basename(gemspec, ".gemspec")

    define_method(:"test_#{name}_holds_its_changelog_and_the_text_of_each_license") do
      files, licenses = listing(folder, File.basename(gemspec))

      assert_empty ["CHANGELOG.md", "LICENSE.txt", *(licenses - [AGPL]).map { "LICENSE-#{it}.txt" }] - files
    end

    define_method(:"test_#{name}_copies_the_agpl_word_for_word") do
      assert_equal File.read(File.join(ROOT, "LICENSES", "#{AGPL}.txt")), File.read(File.join(folder, "LICENSE.txt"))
    end
  end

  private def listing(folder, gemspec)
    output, status = Open3.capture2(Gem.ruby, "-e", LISTING, gemspec, chdir: folder)

    assert_predicate status, :success?

    JSON.parse(output)
  end
end
