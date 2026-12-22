# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

source "https://rubygems.org"

# Each gem under gems/, so that the one bundle at the root loads and checks
# every gem, and adding a gem adds no line here.
Dir.glob("gems/*/*.gemspec", base: __dir__).each { gemspec path: File.dirname(it) }

gem "rake", "~> 13.0"

# The gems that only the checks use.
group :check do
  gem "minitest", "~> 6.0"
  gem "simplecov", "~> 1.3"

  gem "rubocop", "~> 1.93"
  gem "rubycritic", "~> 5.0"
  # RubyCritic loads virtus, which requires ostruct without listing it, and
  # Ruby 4 has ostruct as a bundled gem, which a bundle holds only when listed.
  gem "ostruct", "~> 0.6.3"
  # rostrum-asobi loads fiddle on Windows alone, and doesn't list it, so that no
  # other system installs it. Ruby 4 has it as a bundled gem too.
  gem "fiddle", "~> 1.1"
  # Flog's scores move between releases, and the gate's limit is a score.
  gem "flog", "4.10.0"
  gem "flay", "~> 2.14"
  gem "reek", "~> 6.5"
  gem "steep", "~> 2.2"
  gem "rdoc", "~> 8.1"

  # Galley, DopeSheet, and Foley have repositories of their own. The gate
  # checks that Rostrum's metrics answer what Galley's Type takes (rake
  # seams), and DopeSheet and Foley make a film's motion and its score, so a
  # film that uses them runs in this bundle. No gem of this repository needs
  # any of them to run, so they belong to the checks alone. None is on
  # RubyGems.org, so Bundler installs each from GitHub, at the commit that
  # Gemfile.lock locks.
  gem "galley", git: "https://github.com/setdef/Galley"
  gem "dope_sheet", git: "https://github.com/setdef/DopeSheet"
  gem "foley", git: "https://github.com/setdef/Foley"
end
