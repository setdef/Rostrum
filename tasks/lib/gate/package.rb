# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "dependencies"

module Gate
  class Package < Data.define(:root, :path)
    def self.all(root) = [new(root:, path: "tasks"), *Dir.glob("gems/*/", base: root).sort.map { new(root:, path: it.chomp("/")) }]

    def name = File.basename(path)

    def lib = File.join(path, "lib")

    def sig = File.join(path, "sig")

    def test = File.join(path, "test")

    def lib_files = glob(lib, "**/*.rb")

    def test_files = glob(test, "**/*_test.rb")

    def documented = [lib, sig].select { File.directory?(File.join(root, it)) }

    def dependencies = Dependencies.new(self)

    def test_command(runner) = [Gem.ruby, "-w", "-I", lib, "-I", test, runner, path, *test_files]

    private def glob(folder, pattern) = Dir.glob(File.join(folder, pattern), base: root).sort
  end
end
