# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require "stringio"
require "test_helper"

class AsobiEditsTest < Minitest::Test
  def test_an_edit_applies_at_its_one_place = assert_equal "let b = 2;", Asobi::Edits::Script.new("x.js", "let a = 2;").edit("a", "b").text

  def test_an_edit_whose_place_moved_is_refused
    error = assert_raises(Asobi::Edits::Moved) { Asobi::Edits::Script.new("x.js", "a; a;").edit("a", "b") }

    assert_equal "rostrum-asobi needs asobi 0.4.0: x.js in #{Asobi::VERSION} differs at a", error.message
  end

  def test_a_script_nobody_edits_is_as_asobi_wrote_it = assert_equal File.read(Asobi::Live::WEB_FILES.fetch("/web/flat.js").first), Asobi::Reel.inline_js(Asobi::Live::WEB_FILES.fetch("/web/flat.js").first)

  def test_the_live_view_serves_the_edited_player
    body = serve("/web/paint.js")

    assert_includes body, "function loadImage(src)"
    assert_includes body, "200 OK"
  end

  def test_the_live_view_serves_its_other_files_as_asobi_does = assert_includes serve("/web/flat.css"), "text/css"

  private def serve(address)
    socket = StringIO.new
    Asobi::Live::Server.allocate.__send__(:web_file, socket, address)
    socket.string
  end
end
