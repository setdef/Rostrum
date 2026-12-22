# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    module Reader
      module_function def picture(art) = ::Asobi::Drawing.draw(art, self)

      module_function def rect(*box) = Rects.read(*box)

      module_function def path(commands, fill_rule) = Paths.read(commands, fill_rule)

      module_function def text(*painted) = Texts.read(::Asobi::FontTags::Words.new(*painted))

      module_function def image(node) = Images.read(node)

      module_function def nothing = Rostrum::Group.new(pictures: [])

      module_function def transformed(affine, part) = Rostrum::Placed.new(Matrices.read(affine), picture(part))

      module_function def styled(style, part) = Rostrum::Styled.new(Looks.read(style), picture(part))

      module_function def group(style, parts) = Rostrum::Group.new(pictures: parts.map { picture(it) }, look: Looks.read(style))

      module_function def circle(*) = raise(Unsupported, "a circle")

      module_function def ellipse(*) = raise(Unsupported, "an ellipse")

      module_function def reacting(*) = raise(Unsupported, "a part that reacts")
    end

    class Unsupported < ArgumentError
      def initialize(what) = super("Rostrum's pictures can't hold #{what}, which asobi drew")
    end
  end
end
