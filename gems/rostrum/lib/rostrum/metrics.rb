# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Metrics < Data.define(:ascent, :descent, :cap_height)
    def middle(baseline) = baseline - ((rise - fall) / 2.0)

    private def rise = ascent.round

    private def fall = descent.round
  end
end
