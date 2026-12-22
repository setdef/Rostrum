# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Placed < Data.define(:matrix, :picture)
    def draw(painter) = painter.placed(self)
  end

  class Styled < Data.define(:look, :picture)
    def draw(painter) = painter.styled(self)

    def pictures = [picture]
  end

  class Group < Data.define(:pictures, :look)
    def initialize(pictures:, look: Look.new) = super

    def draw(painter) = painter.group(self)
  end
end
