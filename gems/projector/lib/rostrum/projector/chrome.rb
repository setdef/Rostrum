# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Projector
    module Chrome
      STANDARD = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

      def self.command(given, platform: RUBY_PLATFORM, standard: STANDARD)
        return [given] if given
        return [standard] if platform.include?("darwin") && File.file?(standard)

        raise Refusal, "The asobi camera runs Google Chrome, and it isn't at #{standard}. Give its path with --chrome PATH."
      end
    end
  end
end
