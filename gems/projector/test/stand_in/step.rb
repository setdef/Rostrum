# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# Stands in for Step, which runs only on a Mac, where `require "step"` finds
# it: the one call rostrum-core_graphics' camera makes as it is made.
module Step
  def self.framework(_name) = nil
end
