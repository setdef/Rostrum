# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

class MetricsTest < Minitest::Test
  include Rostrum

  MENLO = Metrics.new(ascent: 17.6, descent: 4.4, cap_height: 11.7)

  def test_the_metrics_are_named_as_galleys_type_takes_them = assert_equal({ ascent: 17.6, descent: 4.4, cap_height: 11.7 }, MENLO.to_h)

  def test_words_stand_on_a_baseline_by_their_ascent_and_descent_rounded_to_whole_pixels = assert_in_delta 93.0, MENLO.middle(100.0)

  def test_words_whose_descent_is_the_larger_stand_below_the_middle_of_their_baseline = assert_in_delta 105.0, Metrics.new(ascent: 2.0, descent: 12.0, cap_height: 1.0).middle(100.0)
end
