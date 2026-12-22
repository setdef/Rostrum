# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Projector
    class Refusal < StandardError; end

    class Order < Data.define(:render, :camera, :folder, :chrome)
      ALONE = "--camera chooses the camera for --render, so it goes with --render"

      def self.parse(arguments, cameras)
        options = {} #: Hash[Symbol, untyped]
        Flags.new(cameras).read(arguments, options)
        of(options).tap { it.check(cameras) }
      end

      def self.of(options) = new(render: options.fetch(:render, false), camera: options[:camera], folder: options.fetch(:output, "out"), chrome: options[:chrome])

      def check(cameras)
        alone_without_render
        known_among(cameras)
      end

      def shooter = camera || "asobi"

      def carry_out(feature, catalog) = feature.booth(folder, catalog.lineup(chrome)).run(self)

      private def alone_without_render = (camera && !render) ? raise(Refusal, ALONE) : nil

      private def known_among(cameras) = cameras.include?(shooter) || raise(Refusal, "There's no camera named #{camera}. The cameras are #{cameras.join(', ')}.")
    end
  end
end
