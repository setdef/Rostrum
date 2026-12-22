# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "io/nonblock"

module Rostrum
  module Asobi
    module Inheritance
      def self.here(commands, answers) = WAYS.fetch(Gem.win_platform?).new(commands, answers)

      def start(program, arguments)
        pipes.each { it.nonblock = false }
        spawn(program, arguments).tap { pipes.each(&:close) }
      end

      def pipes = [commands, answers]

      private def spawn(program, arguments) = Kernel.spawn(*program, *switches, *arguments, **wiring, out: File::NULL, err: File::NULL)

      class Descriptors < Data.define(:commands, :answers)
        include Inheritance

        def switches = []

        def wiring = { 3 => commands, 4 => answers }
      end

      class Handles < Data.define(:commands, :answers, :library, :function)
        include Inheritance

        def initialize(commands:, answers:, library: "ucrtbase.dll", function: "_get_osfhandle") = super

        def switches = ["--remote-debugging-io-pipes=#{numbers.join(',')}"]

        def wiring = pipes.each { it.close_on_exec = false }.then { { close_others: false } }

        # Only Windows needs fiddle, so only this loads it.
        private def numbers
          require "fiddle"
          pipes.map { number.call(it.fileno) }
        end

        # Ruby has no method for a pipe's handle, so the C runtime is asked.
        private def number = Fiddle::Function.new(address, [Fiddle::TYPE_INT], Fiddle::TYPE_INTPTR_T)

        private def address = Fiddle.dlopen(library)[function]
      end

      # By whether the system is Windows.
      WAYS = { true => Handles, false => Descriptors }.freeze
    end
  end
end
