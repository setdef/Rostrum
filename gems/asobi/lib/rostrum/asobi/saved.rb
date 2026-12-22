# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    module Saved
      def saved = Dir.mktmpdir("rostrum-asobi-") { |folder| yield File.join(folder, "page.html").tap { File.write(it, html) } }
    end
  end
end
