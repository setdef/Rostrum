# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# Stands in for Chrome driven over --remote-debugging-pipe: reads NUL-separated
# JSON commands on fd 3 and answers on fd 4, or on the Windows handles that
# --remote-debugging-io-pipes gives, NUL-terminated, as Chrome does,
# loading a page fires Page.loadEventFired, and each screenshot is a numbered
# "PNG", and the page's measurements are a fixed few numbers. It notes its
# arguments and each command, as JSON lines, in the file its first argument
# names, and "exited" when its commands end, and fails at once when that name has
# "broken" in it, as a Chrome that won't start does. A file that is there
# keeps what Chrome noted before.
require "json"

log = ARGV.shift
exit 1 if log.include?("broken")
handles = ARGV.grep(/\A--remote-debugging-io-pipes=/).flat_map { it.split("=").last.split(",").map(&:to_i) }
unless handles.empty?
  require "fiddle"
  open_handle = Fiddle::Function.new(Fiddle.dlopen("ucrtbase.dll")["_open_osfhandle"], [Fiddle::TYPE_INTPTR_T, Fiddle::TYPE_INT], Fiddle::TYPE_INT)
end
reading, writing = handles.empty? ? [3, 4] : handles.zip([File::RDONLY, File::WRONLY]).map { |handle, mode| open_handle.call(handle, mode | File::BINARY) }
commands = IO.new(reading, "rb")
answers = IO.new(writing, "wb")
notes = File.open(log, "a")
notes.sync = true
notes.puts JSON.generate(ARGV)
shots = 0
answer = -> (message) { answers.write(JSON.generate(message), "\0") && answers.flush }
results = {
  "Target.createTarget" => -> { { targetId: "tab" } },
  "Target.attachToTarget" => -> { { sessionId: "session" } },
  "Page.captureScreenshot" => -> { { data: ["PNG #{shots += 1}"].pack("m0") } },
  "Runtime.evaluate" => -> { { result: { value: { width: 30, ascent: 9, descent: 2, cap_height: 6.5 } } } },
}
while (line = commands.gets("\0", chomp: true))
  command = JSON.parse(line)
  notes.puts JSON.generate(command.slice("method", "params", "sessionId"))
  answer.call({ method: "Target.targetCreated" })
  answer.call({ id: command.fetch("id"), result: results.fetch(command.fetch("method"), -> { {} }).call })
  answer.call({ method: "Page.loadEventFired" }) if command.fetch("method") == "Page.navigate"
end
notes.puts JSON.generate("exited")
