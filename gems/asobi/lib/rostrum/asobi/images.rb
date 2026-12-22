# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    module Images
      DATA = "data:image/png;base64,"

      module_function def read(node)
        left, top, width, height = node.frame
        Rostrum::Image.new(png: png(node.src), x: left, y: top, width:, height:)
      end

      module_function def write(image) = ::Asobi::Image.new(uri(image.png), image.width, image.height)

      module_function def png(uri) = uri.delete_prefix(DATA).unpack1("m0").to_s

      module_function def uri(png) = "#{DATA}#{[png].pack('m0')}"
    end
  end
end
