# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# Stands in for Lota, which draws only in a game's window: modules that keep
# each call to Lota::Graphics, by name and arguments, and answer the few
# whose answers the camera reads.
module StandInLota
  Font = Data.define(:data, :size, :dpi_scale) do
    def width(text) = 10.0 * text.size
    def ascent = 37
    def descent = -9
  end
  # What Lota::Font::Rasterizer answers: a glyph whose top is three quarters
  # of its size, in pixels at the DPI scale, above the baseline.
  Rasterizer = Data.define(:data, :size, :dpiscale) do
    def glyph_data(text) = Glyph.new(text, [2, (size * dpiscale * 0.75).to_i])
  end
  Glyph = Data.define(:text, :bearing)
  Picture = Data.define(:data) do
    def width = 4.0
    def height = 2.0
  end
  Pixels = Data.define(:string)
  # A canvas, its options in a Hash after its size, as Lota takes them.
  Canvas = Struct.new(:width, :height, :options)
  Transform = Struct.new(:matrix)

  # +dpi_scale+ is the screen's, which every font and rasterizer is made at.
  def self.new(dpi_scale: 1.0)
    calls = []
    made = []
    graphics = Module.new do
      define_singleton_method(:calls) { calls }
      define_singleton_method(:made) { made }
      define_singleton_method(:method_missing) { |name, *arguments, **options| (calls << [name, *arguments, *(options.empty? ? [] : [options])]) && nil }
      define_singleton_method(:respond_to_missing?) { |*| true }
      define_singleton_method(:readback_texture) { |canvas| Pixels.new("\x7F".b * (canvas.width * canvas.height * 4)) }
    end
    graphics.const_set(:Canvas, Canvas)
    graphics.const_set(:Font, Module.new { define_singleton_method(:new) { |data, size| Font.new(data, size, dpi_scale).tap { made << it } } })
    graphics.const_set(:Image, Picture)
    lota = Module.new
    lota.const_set(:Graphics, graphics)
    lota.const_set(:Filesystem, Module.new { def self.new_file_data(bytes, name) = [[name, bytes.bytesize]] })
    lota.const_set(:Font, Module.new.tap { it.const_set(:Rasterizer, Module.new { define_singleton_method(:new) { |data, size, dpiscale:| Rasterizer.new(data, size, dpiscale).tap { made << it } } }) })
    lota.const_set(:Math, Module.new { def self.triangulate(points) = [points] }.tap { it.const_set(:Transform, Transform) })
    lota
  end
end
