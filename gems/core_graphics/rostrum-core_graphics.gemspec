# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

Gem::Specification.new do |spec|
  spec.name = "rostrum-core_graphics"
  spec.version = "0.1.0"
  spec.authors = ["setdef"]
  spec.summary = "A camera for Rostrum that draws films with Apple's Core Graphics and Core Text on macOS, through Step"
  spec.homepage = "https://github.com/setdef/Rostrum"
  spec.license = "AGPL-3.0-or-later"
  spec.required_ruby_version = ">= 4.0"
  spec.files = Dir["lib/**/*.rb", "sig/**/*.rbs", "README.md", "CHANGELOG.md", "LICENSE*.txt"]
  spec.add_dependency "rostrum", "~> 0.1"
  spec.metadata["rubygems_mfa_required"] = "true"
end
