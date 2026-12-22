# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Projector
    class Cameras
      BUILT_IN = %w[asobi core_graphics].freeze

      def self.core_graphics
        require "step"
        require "rostrum/core_graphics"
        # Step has no signatures for Steep to read, and the gem doesn't load
        # it until this camera is chosen, so it is looked up by name.
        Rostrum::CoreGraphics::Camera.new(step: Object.const_get(:Step))
      end

      def initialize(added)
        taken = BUILT_IN & added.keys
        raise ArgumentError, "The projector already has a camera named #{taken.join(' and ')}" unless taken.empty?

        @added = added
      end

      def names = [*BUILT_IN, *@added.keys]

      def lineup(chrome) = Lineup.new({ "asobi" => -> { Rostrum::Asobi::Camera.new(chrome: Chrome.command(chrome)) }, "core_graphics" => -> { Cameras.core_graphics }, **@added })
    end
  end
end
