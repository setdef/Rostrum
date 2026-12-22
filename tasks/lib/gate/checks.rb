# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "open3"

module Gate
  class Checks
    def initialize(names, command: -> (name) { [Gem.ruby, "-S", "rake", name] })
      @names = names
      @command = command
    end

    def run(out) = @names.map { Check.new(it, @command.call(it)) }.filter_map { it.report(out) }

    class Check
      def initialize(name, command)
        @name = name
        @run = Thread.new { Open3.capture2e(*command) }
      end

      def report(out)
        output, status = @run.value
        out.puts "rake #{@name}", output
        @name unless status.success?
      end
    end
  end
end
