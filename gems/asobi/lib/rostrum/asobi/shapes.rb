# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    module Rects
      module_function def read(*box)
        left, top, width, height = box #: [Float, Float, Float, Float]
        Rostrum::Rect.new(x: left, y: top, width:, height:)
      end

      module_function def write(rect) = ::Asobi::Rect.new(w: rect.width, h: rect.height)
    end

    module Paths
      module_function def read(commands, fill_rule) = Rostrum::Path.new(commands:, fill_rule:)

      module_function def write(path) = ::Asobi::Path.new(commands: path.commands, fill_rule: path.fill_rule)
    end
  end
end
