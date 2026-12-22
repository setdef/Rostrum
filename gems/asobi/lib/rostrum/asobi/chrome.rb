# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "fileutils"
require "tmpdir"

module Rostrum
  module Asobi
    class Chrome
      SWITCHES = %w[--headless --remote-debugging-pipe --force-color-profile=srgb --hide-scrollbars --mute-audio --no-first-run --no-default-browser-check].freeze

      def self.open(command, &) = Dir.mktmpdir("rostrum-asobi-") { |profile| new(command, profile).using(&) }

      def self.start(command) = new(command, Dir.mktmpdir("rostrum-asobi-")).tap { |chrome| at_exit { chrome.finish } }

      def self.arguments(profile) = [*SWITCHES, "--user-data-dir=#{profile}", "about:blank"]

      def initialize(command, profile)
        @profile = profile
        @pipes = Pipes.open
        @pid = @pipes.start(command, Chrome.arguments(profile))
        @id = 0
      end

      def using
        yield self
      ensure
        stop
      end

      def finish
        stop
        FileUtils.rm_rf(@profile)
      end

      def call(method, session = nil, **params) = @pipes.write(Command.new(@id += 1, method, params, session)) && answer.fetch("result")

      def until_message = loop do
        message = @pipes.read
        return message if yield message
      end

      def tab(width, height) = Tab.new(self, width, height)

      private def stop
        @pipes.input.close
        @pid&.then { Process.wait(it) }
        @pid = nil
      end

      private def answer = until_message { it["id"] == @id }
    end
  end
end
