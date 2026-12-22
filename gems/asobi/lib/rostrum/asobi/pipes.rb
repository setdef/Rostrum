# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "json"

module Rostrum
  module Asobi
    class Pipes < Data.define(:commands, :input, :output, :answers)
      def self.open = new(*Array.new(2) { IO.pipe(binmode: true) }.flatten)

      def start(program, arguments) = Inheritance.here(commands, answers).start(program, arguments)

      def write(command) = input.write(command.to_s)

      def read = JSON.parse(output.gets("\0", chomp: true) || raise(IOError, "Chrome stopped answering"))
    end

    class Command < Data.define(:id, :method, :params, :session)
      def to_s = "#{JSON.generate({ id:, method:, params:, sessionId: session }.compact)}\0"
    end
  end
end
