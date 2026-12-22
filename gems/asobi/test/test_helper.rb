# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require "tmpdir"
require "zlib"
require "rostrum/asobi"

# A 4 by 2 PNG of red, in a folder of its own.
module Red
  def self.chunk(type, data) = [data.bytesize].pack("N") + type + data + [Zlib.crc32(type + data)].pack("N")

  PNG = "\x89PNG\r\n\x1A\n".b + chunk("IHDR", [4, 2, 8, 2, 0, 0, 0].pack("NNC5")) +
    chunk("IDAT", Zlib.deflate(("\0".b + ("\xFF\0\0".b * 4)) * 2)) + chunk("IEND", "")
  PATH = File.join(Dir.mktmpdir, "red.png").tap { File.binwrite(it, PNG) }
  Minitest.after_run { FileUtils.rm_rf(File.dirname(PATH)) }
end
