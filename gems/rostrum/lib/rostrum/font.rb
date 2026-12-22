# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Font < Data.define(:family, :size, :weight, :spacing)
    def initialize(family:, size:, weight: 400, spacing: 0.0) = super
  end
end
