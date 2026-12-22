# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

module Asobi
  class Image
    module Sketch
      def self.file_asking = caller_locations.map { file(it) }.find { !inside?(it) }

      def self.file(location) = (location.absolute_path || location.path).to_s

      def self.inside?(file) = file.start_with?("#{LIBRARY}/", "#{__dir__}/")

      def self.folder = on_disk(file_asking)&.then { File.dirname(it) } || Dir.pwd

      def self.on_disk(file) = (File.expand_path(file) if file && File.file?(file))
    end
  end
end
