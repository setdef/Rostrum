# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "manifest"

module Gate
  class Dependencies
    def self.gem(package) = gemspecs(package).first&.delete_suffix(".gemspec")

    def self.gemspecs(package) = Dir.glob("*.gemspec", base: File.join(package.root, package.path))

    def initialize(package)
      @root = package.root
      @sig = package.sig
    end

    def libraries = names - gems.keys

    def signatures = [@sig, *inherited].uniq

    private def inherited = listed.flat_map { it.dependencies.signatures }

    private def listed = gems.slice(*names).values

    private def names = Manifest.new(File.join(@root, @sig, "manifest.yaml")).libraries

    private def gems = Package.all(@root).to_h { [Dependencies.gem(it), it] }
  end
end
