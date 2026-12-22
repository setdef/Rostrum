# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

Gem::Specification.new do |spec|
  spec.name = "rostrum"
  spec.version = "0.1.0"
  spec.authors = ["setdef"]
  spec.summary = "Films made into files: a picture for every frame, shot by a camera you choose, a WAVE file for the score, and a video of both"
  spec.homepage = "https://github.com/setdef/Rostrum"
  spec.license = "AGPL-3.0-or-later"
  spec.required_ruby_version = ">= 4.0"
  spec.files = Dir["lib/**/*.rb", "sig/**/*.rbs", "README.md", "CHANGELOG.md", "LICENSE*.txt"]
  spec.metadata["rubygems_mfa_required"] = "true"
end
