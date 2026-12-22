# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Projector
    class Booth < Data.define(:feature, :output, :lineup)
      def run(order) = order.render ? shoot(order.shooter) : show

      def show
        output.write_once(feature)
        screening(preview).show
      end

      def shoot(name) = (name == "asobi") ? print_with_page : render(lineup.camera(name), as: name)

      def render(camera, as:) = take(camera, output.video(as))

      def print_with_page = output.save(screening(take(asobi)))

      def screening(film) = Rostrum::Asobi::Screening.new(film:, score: output.wave)

      private def take(camera, video = output.video) = output.record(feature.scored(camera), camera, video)

      private def preview = feature.shot_by(asobi)

      private def asobi = lineup.camera("asobi")
    end
  end
end
