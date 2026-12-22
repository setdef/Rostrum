# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    module Paints
      module_function def read(css) = css && (css.is_a?(String) ? color(css) : raise(Unsupported, "a gradient"))

      NONE = :none

      module_function def color(css) = ::Asobi::Canvas.rgba(css)&.then { |red, green, blue, alpha| Rostrum::Color.new(red:, green:, blue:, alpha: alpha.to_f) } || NONE

      module_function def shade(css) = color(css).then { it.is_a?(Rostrum::Color) ? it : raise(Unsupported, "a shadow of no color") }

      module_function def write(paint) = paint && css(paint)

      module_function def css(paint) = paint.is_a?(Rostrum::Color) ? "rgba(#{paint.red}, #{paint.green}, #{paint.blue}, #{::Asobi.fmt(paint.alpha)})" : "none"
    end

    module Numbers
      module_function def read(number) = number

      module_function def write(number) = number
    end
  end
end
