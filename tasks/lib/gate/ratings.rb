# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "json"

module Gate
  class Ratings
    def initialize(report) = @ratings = JSON.parse(report).fetch("analysed_modules").to_h { [it.fetch("path"), it.fetch("rating")] }

    def below_a = @ratings.reject { |_, rating| rating == "A" }.map { |path, rating| "#{path} is rated #{rating}" }
  end
end
