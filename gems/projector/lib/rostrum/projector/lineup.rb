# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  class Projector
    class Lineup < Data.define(:loaders)
      def camera(name)
        loaders.fetch(name).call
      rescue LoadError => error
        raise Refusal, "The #{name} camera won't load: #{error.message}"
      end
    end
  end
end
