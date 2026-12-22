# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Projector
    class Feature < Data.define(:name, :score, :film)
      def shot_by(camera) = film.call(camera)

      def scored(camera) = shot_by(camera).with(score: wave)

      def wave = score.call

      def booth(folder, lineup) = Booth.new(feature: self, output: Output.new(folder:, name:), lineup:)
    end
  end
end
