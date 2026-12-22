# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

module Asobi
  class Image
    class Source
      def self.named(name) = (path = path_of(name)).strip.empty? ? raise(Image.error(:image_needs_file, got: name.inspect)) : new(path)

      def self.path_of(name)
        File.path(name)
      rescue TypeError
        ""
      end

      def initialize(name)
        @name = name
        @folder = Sketch.folder
        @bytes = File.binread(path)
        @size = Size.of(@bytes, name)
      end

      def image(width, height)
        across, along = @size.fit(width, height)
        Image.new("data:image/png;base64,#{[@bytes].pack('m0')}", across, along)
      end

      private def path
        path = File.expand_path(@name, @folder)
        File.file?(path) ? path : raise(Image.error(:image_missing, file: @name.inspect, folder: @folder))
      end
    end
  end
end
