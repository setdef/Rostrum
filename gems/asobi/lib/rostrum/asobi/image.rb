# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "edits"

module Asobi
  class Image < Picture.define(:src, :w, :h) do
    # Picture.define takes a block of the picture's methods; Image's are in its class body, where Steep checks them.
  end
    def box(matrix) = Asobi::Box.of_rect(w, h, matrix)

    def frame = box(IDENTITY).then { [it.x0, it.y0, it.width, it.height] }

    def inspect = "#<Asobi::Image #{Asobi.fmt(w)} x #{Asobi.fmt(h)}>"

    alias_method :to_s, :inspect

    # Chrome 159, Firefox 162, and WebKit 27.2 turn a JPEG by its Exif orientation:
    # they draw one stored as 40 x 20 with orientation 6 as 20 x 40.
    PNG = /\A\x89PNG\r\n\x1A\n.{4}IHDR(.{4})(.{4})/mn
    LIBRARY = File.dirname(Asobi.method(:show).source_location.to_a.first.to_s)
    EXAMPLE = "image(\"photo.png\", width: 200)"

    def self.error(key, **details) = Messages.error(ArgumentError, key, **details)

    def self.length(value, name) = value && Shapes.size(value, :image, name, EXAMPLE)

    module Word
      module_function def image(name, width: nil, height: nil) = Source.named(name).image(Image.length(width, :width), Image.length(height, :height))
    end
  end

  Messages.add(:image_needs_file,
    en: "image needs the name of a PNG file, like image(\"photo.png\"). You gave %{got}.",
    ja: "image には PNG ファイルの名前を渡してください（いまは %{got}）。例：image(\"photo.png\")")
  Messages.add(:image_missing,
    en: "image can't find %{file} in %{folder}. Put the file next to the sketch, like image(\"photo.png\")",
    ja: "%{folder} に %{file} が見つかりません。ファイルをスケッチと同じフォルダに置いてください。例：image(\"photo.png\")")
  Messages.add(:image_kind,
    en: "image can show only PNG files, like image(\"photo.png\"). %{got} is not one.",
    ja: "image で使えるのは PNG ファイルだけです（%{got} は違います）。例：image(\"photo.png\")")

  Image.prepend(Memo::Boxes)
  Shapes.prepend(Image::Word)
end

require_relative "image_size"
require_relative "image_sketch"
require_relative "image_source"
