# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    module Writer
      module_function def art(picture) = picture.draw(Writer)

      module_function def rect(rect) = at(rect.middle, Rects.write(rect))

      module_function def path(path) = Paths.write(path)

      module_function def words(words) = at([words.x, words.y], Texts.write(words))

      module_function def image(image) = at(image.middle, Images.write(image))

      module_function def placed(placed) = ::Asobi::Transformed.new(art(placed.picture), Matrices.write(placed.matrix))

      module_function def styled(styled) = Looks.around(styled.look, art(styled.picture))

      module_function def group(group) = ::Asobi::Many.new(items: arts(group.pictures), style: Looks.write(group.look))

      module_function def arts(pictures) = pictures.map { art(it) }

      module_function def at(point, art)
        right, down = point
        (right.zero? && down.zero?) ? art : ::Asobi::Transformed.new(art, ::Asobi::Affine.translate(right, down))
      end
    end
  end
end
