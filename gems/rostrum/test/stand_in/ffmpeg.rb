# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# Stands in for ffmpeg: writes the arguments it was given and how many bytes
# came on standard input to the file its last argument names, as JSON, and
# fails, as ffmpeg does with an error, when that name has "broken" in it.
require "json"

path = ARGV.last
File.write(path, JSON.generate(arguments: ARGV, bytes: $stdin.binmode.read.bytesize))
exit 1 if path.include?("broken")
