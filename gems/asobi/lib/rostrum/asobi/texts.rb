# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    module Texts
      module_function def read(words) = words.centered? ? centered(words) : raise(Unsupported, "words lined up by their #{words.origin}")

      module_function def centered(words) = Rostrum::Words.new(text: words.string, font: font(words), x: words.x, y: words.y)

      module_function def font(words) = FontNames.new(words.font).font(words.size)

      module_function def write(words)
        font = words.font
        ::Asobi::Text.new(string: words.text, size: font.size, font: FontNames.of(font).to_s)
      end
    end
  end
end
