# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Stage < Data.define(:width, :height, :background)
    def whole = Rect.new(x: 0.0, y: 0.0, width: width.to_f, height: height.to_f)

    def backdrop = Styled.new(Look.new(fill: background), whole)

    def frame(format, bytes) = Frame.new(width:, height:, format:, bytes:)
  end

  class Frame < Data.define(:width, :height, :format, :bytes); end
end
