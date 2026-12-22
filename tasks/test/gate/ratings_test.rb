# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "json"
require "gate/ratings"

class RatingsTest < Minitest::Test
  def test_lists_each_file_that_rubycritic_rates_below_a
    ratings = Gate::Ratings.new(report("lib/a.rb" => "A", "lib/b.rb" => "B", "lib/f.rb" => "F"))

    assert_equal ["lib/b.rb is rated B", "lib/f.rb is rated F"], ratings.below_a
  end

  def test_lists_none_when_every_file_is_rated_a = assert_empty Gate::Ratings.new(report("lib/a.rb" => "A")).below_a

  private def report(ratings) = JSON.generate(score: 90.0, analysed_modules: ratings.map { |path, rating| { path:, rating: } })
end
