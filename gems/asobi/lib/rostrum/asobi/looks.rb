# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    module Looks
      FIELDS = { fill: Paints, stroke: Paints, stroke_width: Numbers, opacity: Numbers, effects: Effects }.freeze

      module_function def read(style)
        known!(unknown(style))
        Rostrum::Look.new(**translated(:read) { style[it] })
      end

      module_function def known!(keys) = keys.empty? || raise(Unsupported, "a look's #{keys.join(' and ')}")

      module_function def unknown(style) = style.keys - FIELDS.keys

      module_function def write(look) = translated(:write) { look.public_send(it) }.compact

      module_function def translated(way) = FIELDS.to_h { |name, kind| [name, kind.public_send(way, yield(name))] }

      module_function def around(look, art) = dressed(write(look), art)

      module_function def dressed(style, art) = style.key?(:effects) ? ::Asobi::Styled.new(art:, style:) : ::Asobi.restyle(art) { it.merge(style) }
    end
  end
end
