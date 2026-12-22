# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

Gem::Specification.new do |spec|
  spec.name = "rostrum-asobi"
  spec.version = "0.1.0"
  spec.authors = ["setdef"]
  spec.summary = "A camera for Rostrum that draws films with asobi in Chrome, and asobi's pictures as Rostrum's"
  spec.homepage = "https://github.com/setdef/Rostrum"
  spec.licenses = ["AGPL-3.0-or-later", "MIT-0"]
  spec.required_ruby_version = ">= 4.0"
  spec.files = Dir["lib/**/*.rb", "sig/**/*.rbs", "README.md", "CHANGELOG.md", "LICENSE*.txt"]
  # The patches edit asobi 0.4.0's player scripts by their text.
  spec.add_dependency "asobi", "= 0.4.0"
  spec.add_dependency "rostrum", "~> 0.1"
  spec.metadata["rubygems_mfa_required"] = "true"
end
