# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    class Camera
      def initialize(chrome:)
        @chrome = chrome
        @ruler = Ruler.new(chrome)
      end

      def metrics(font) = @ruler.metrics(font)

      def width(text, font) = @ruler.width(text, font)

      def shoot(stage, pictures, &) = Chrome.open(@chrome) { it.tab(stage.width, stage.height).show(Page.all(stage, pictures), &) }
    end
  end
end
