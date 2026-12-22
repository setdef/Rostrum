# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Upright
    def middle = [across, along]

    private def across = x + (width / 2.0)

    private def along = y + (height / 2.0)
  end

  class Rect < Data.define(:x, :y, :width, :height)
    include Upright

    def draw(painter) = painter.rect(self)

    def to_a = [x, y, width, height]
  end

  class Path < Data.define(:commands, :fill_rule)
    def initialize(commands:, fill_rule: :nonzero) = super

    def draw(painter) = painter.path(self)
  end

  class Words < Data.define(:text, :font, :x, :y)
    def draw(painter) = painter.words(self)
  end

  class Image < Data.define(:png, :x, :y, :width, :height)
    include Upright

    def draw(painter) = painter.image(self)
  end
end
