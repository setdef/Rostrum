# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Projector
    class Flags
      HELP = %w[-h --help].freeze
      USAGE = "Usage: %s [--render] [--camera NAME] [--output DIR] [--chrome PATH]"
      SUMMARY = "\nWithout --render, shows the film in asobi's live view, which follows each save of its code.\n\nOptions:"
      RENDER = ["--render", "Writes the film's files: its score, and the asobi camera's video and page, or another camera's video"].freeze
      OTHERS = [
        ["--output DIR", "The folder for the files (out unless given)"],
        ["--chrome PATH", "The Google Chrome that the asobi camera runs"],
        ["-h", "--help", "Prints this help"],
].freeze

      def self.help?(arguments) = arguments.intersect?(HELP)

      def initialize(cameras) = @cameras = cameras

      def help = parser.help

      def read(arguments, options)
        none_left(parser.parse(arguments, into: options))
      rescue OptionParser::ParseError => error
        raise refusal(error.message)
      end

      private def none_left(rest) = rest.empty? || raise(refusal("#{rest.first} isn't an argument the command takes"))

      private def refusal(message) = Refusal.new("#{message}\n\n#{help.chomp}")

      private def parser
        OptionParser.new(usage) do |parser|
          parser.separator(SUMMARY)
          flags.each { parser.on(*it) }
        end
      end

      private def usage = format(USAGE, File.basename($PROGRAM_NAME))

      private def flags = [RENDER, ["--camera NAME", "The camera that shoots the video with --render: #{@cameras.join(', ')} (asobi unless given)"], *OTHERS]
    end
  end
end
