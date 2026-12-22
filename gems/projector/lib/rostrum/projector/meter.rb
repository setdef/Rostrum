# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Projector
    class Meter
      def self.around(camera, film, path) = $stderr.tty? ? new(camera, film.count, File.basename(path)) : camera

      def initialize(camera, frames, label)
        @camera = camera
        @frames = frames
        @label = label
      end

      def shoot(stage, pictures)
        shot = 0
        @camera.shoot(stage, pictures) do |frame|
          yield frame
          $stderr.print "\r#{@label}: #{shot += 1} of #{@frames} frames"
        end
        $stderr.puts
      end
    end
  end
end
