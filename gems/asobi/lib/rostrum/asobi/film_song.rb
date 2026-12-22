# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "edits"

module Asobi
  Edits.add("check.js", {
    "controls: false, pending: true };" => "controls: false, pending: true, film: true };",
    "var SONG = fields(\"id:I src:Y volume:?a\");" => "var SONG = fields(\"id:I src:Y volume:?a film:?=\");",
  })

  # asobi 0.4.0 plays a page's song round and round from the first click, on its
  # own clock, while a clicked picture plays on the page's. A film's score plays
  # once, a click restarts it with the picture, and the picture keeps to it.
  Edits.add("player.js", {
    "return { id: String(s.id || s.src), src: s.src, volume:" => "return { film: s.film === true, id: String(s.id || s.src), src: s.src, volume:",
    "(sound.songs[id] = { id: id, src: s.src, volume: s.volume, users: []," => "(sound.songs[id] = { film: s.film, id: id, src: s.src, volume: s.volume, users: [],",
    "a.loop = true;" => "a.loop = !e.film;",
    "  function songStop(e) {" => <<~JS.chomp,
      // The seconds a film's clicked picture has played: its score's, so the picture
      // waits for the score to start and never drifts from it. A score that can't
      // play, or has played to its end before the film does, leaves the picture on
      // the page's clock, +since+.
      function scoreSeconds(songs, token, since) {
        for (var id in songs) {
          var e = songs[id];
          if (e.film && e.el && !e.blocked && !e.failed && !e.el.ended && e.users.indexOf(token) >= 0) return e.el.currentTime;
        }
        return since;
      }

      function restartScores(token) {
        for (var id in sound.songs) {
          var e = sound.songs[id];
          if (e.film && e.el && e.users.indexOf(token) >= 0) { e.el.currentTime = 0; songPlay(e); }
        }
      }

      function songStop(e) {
    JS
    "(v = Math.max(0, c - s)) > d.length" => "(v = Math.max(0, d.turn === \"click\" ? scoreSeconds(sound.songs, token, c - s) : c - s)) > d.length",
    "else playFrom[pic ? id : id + \"|\" + list[i].k] = c; // a new click restarts it" =>
      "else playFrom[pic ? id : id + \"|\" + list[i].k] = c, restartScores(token); // a new click restarts it, and a film's score",
    "fxBus: fxBus, bandDb:" => "fxBus: fxBus, scoreSeconds: scoreSeconds, bandDb:",
  })
end
