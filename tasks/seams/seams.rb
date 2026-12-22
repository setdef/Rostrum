# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# Steep checks this module against the signatures of Rostrum and Galley,
# and nothing runs it.
module Seams
  def self.type_from(metrics) = Galley::Type.new(**metrics.to_h)
end
