# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Lota
    class Typeface
      def initialize(lota, files)
        @lota = lota
        @files = files
        @faces = {}
      end

      def face(font) = @faces[font] ||= Face.new(self, font)

      def font(font) = graphics.const_get(:Font).new(file(font), font.size)

      def rasterizer(font, drawn) = @lota.const_get(:Font).const_get(:Rasterizer).new(file(font), font.size, dpiscale: drawn.dpi_scale)

      private def graphics = @lota.const_get(:Graphics)

      private def file(font) = data(path(font.family))

      private def path(family) = @files.fetch(family.split(", ").first)

      private def data(path) = @lota.const_get(:Filesystem).new_file_data(File.binread(path), File.basename(path)).first
    end
  end
end
