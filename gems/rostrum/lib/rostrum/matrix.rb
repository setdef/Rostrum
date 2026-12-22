# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Matrix < Data.define(:a, :b, :c, :d, :e, :f)
    def self.translation(right, down) = new(a: 1.0, b: 0.0, c: 0.0, d: 1.0, e: right, f: down)

    def to_a = [a, b, c, d, e, f]

    def determinant = (a * d) - (b * c)

    def stretch = Math.sqrt(determinant.abs)
  end
end
