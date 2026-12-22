# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require "asobi"
require "asobi/live"

module Asobi
  module Edits
    LIST = Hash.new { |list, file| list[file] = {} }

    def self.add(file, edits) = LIST[file].merge!(edits)

    def self.apply(path, js) = Script.new(File.basename(path), js).edited

    class Script < Data.define(:name, :text)
      def edited
        script = self #: Script
        LIST[name].reduce(script) { |edited, (old, new)| edited.edit(old, new) }.text
      end

      def edit(old, new) = once?(old) ? replaced(old, new) : raise(Moved.new(name, old))

      def replaced(old, new) = with(text: text.sub(old) { new })

      def once?(old) = text.scan(old).size == 1
    end

    class Moved < RuntimeError
      def initialize(name, old) = super("rostrum-asobi needs asobi 0.4.0: #{name} in #{VERSION} differs at #{old.strip}")
    end

    module Player
      def inline_js(path) = Edits.apply(path, super)
    end

    module Serve
      private def web_file(socket, address)
        path, type = Live::WEB_FILES[address]
        return super unless Reel::PAINTER.include?(path)

        respond(socket, "200 OK", type, Reel.inline_js(path).b)
      end
    end
  end

  Reel.singleton_class.prepend(Edits::Player)
  Live::Server.prepend(Edits::Serve)
end
