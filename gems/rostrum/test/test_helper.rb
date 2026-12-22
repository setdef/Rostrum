# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "rostrum"

# A painter that notes the kind of each picture it is handed, and walks
# into arrangements, as a camera does.
class Notebook
  attr_reader :notes

  def initialize = @notes = []

  def rect(rect) = @notes << [:rect, rect.x]

  def path(path) = @notes << [:path, path.commands.size]

  def words(words) = @notes << [:words, words.text]

  def image(image) = @notes << [:image, image.width]

  def placed(placed) = (@notes << [:placed, placed.matrix.e]) && placed.picture.draw(self)

  def styled(styled) = (@notes << [:styled, styled.look.opacity]) && styled.picture.draw(self)

  def group(group) = (@notes << [:group, group.pictures.size]) && group.pictures.each { it.draw(self) }
end
