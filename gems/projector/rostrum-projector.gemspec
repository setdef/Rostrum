# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

Gem::Specification.new do |spec|
  spec.name = "rostrum-projector"
  spec.version = "0.1.0"
  spec.authors = ["setdef"]
  spec.summary = "The command for a film made with Rostrum: shows it in asobi's live view while you edit it, or writes its score, page, and video with a camera chosen by name"
  spec.homepage = "https://github.com/setdef/Rostrum"
  spec.license = "AGPL-3.0-or-later"
  spec.required_ruby_version = ">= 4.0"
  spec.files = Dir["lib/**/*.rb", "sig/**/*.rbs", "README.md", "CHANGELOG.md", "LICENSE*.txt"]
  spec.add_dependency "rostrum-asobi", "~> 0.1"
  spec.add_dependency "rostrum", "~> 0.1"
  spec.metadata["rubygems_mfa_required"] = "true"
end
