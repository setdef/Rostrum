# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Ink < Data.define(:alpha, :tint)
      def of(color) = (tint || color).faded(alpha).fractions.to_a
    end
  end
end
