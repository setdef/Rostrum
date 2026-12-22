# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "json"
require "test_helper"

class ScreeningTest < Minitest::Test
  include Rostrum

  Wipe = Data.define(:width) do
    def at(time) = Rect.new(0.0, 0.0, width * time, 2.0)
  end

  STAGE = Stage.new(4, 2, Color.new(18, 16, 13))
  FILM = Film.new(seconds: 0.05, stage: STAGE, scene: Wipe.new(80.0))

  def setup = @folder = Dir.mktmpdir("rostrum-asobi-")

  def teardown
    ::Asobi::Sketch.forget
    FileUtils.rm_rf(@folder)
  end

  def test_a_saved_page_plays_the_film_once_from_a_click = assert_equal ["react", { "turn" => "click" }], saved.fetch("scene").first(2)

  def test_a_click_anywhere_on_the_stage_starts_the_film = assert_equal [-2, -1, 4, 2], saved.fetch("scene").dig(2, 4)

  def test_a_saved_page_holds_a_frame_for_each_of_the_films = assert_equal FILM.count, saved.dig("frames", 0).size

  def test_a_saved_page_is_the_stage_in_its_color = assert_equal [[-2, -1, 4, 2], [18, 16, 13, 1]], saved.values_at("view", "background")

  def test_a_saved_page_plays_the_score_as_a_films = assert_equal [true, "data:audio/wav;base64,"], saved(score: wave).fetch("song").then { [it["film"], it["src"][0, 22]] }

  def test_a_page_without_a_score_has_no_song = refute saved.key?("song")

  def test_a_song_that_is_no_films_score_is_as_asobi_plays_it = assert_equal %w[id src], ::Asobi::Song.open(wave("song.wav")).entry.keys

  def test_the_live_view_shows_the_film_once_from_a_click_with_its_score
    live { Rostrum::Asobi::Screening.new(film: FILM, score: wave).show }
    reel = ::Asobi::Sketch.reel

    assert_equal [["react", { "turn" => "click" }], true], [reel.fetch("scene").first(2), reel.dig("song", "film")]
  end

  def test_the_live_view_of_a_film_without_a_score_plays_no_song
    live { Rostrum::Asobi::Screening.new(film: FILM).show }

    assert_nil ::Asobi::Sketch.song
  end

  def test_a_film_longer_than_the_player_keeps_is_refused
    long = FILM.with(seconds: (Rostrum::Asobi::Page::MINUTE + 1).fdiv(FILM.fps))
    assert_raises(ArgumentError) { Rostrum::Asobi::Screening.new(film: long) }
  end

  def test_only_a_film_at_the_players_frames_a_second_is_shown = assert_raises(ArgumentError) { Rostrum::Asobi::Screening.new(film: FILM.with(fps: 30)) }

  # An empty mono WAVE file at 48 kHz, which asobi plays as a song.
  EMPTY_WAVE = ["RIFF", 36, "WAVE", "fmt ", 16, 1, 1, 48_000, 96_000, 2, 16, "data", 0].pack("a4Va4a4VvvVVvva4V")

  private def wave(name = "score.wav") = File.join(@folder, name).tap { File.binwrite(it, EMPTY_WAVE) }

  private def saved(score: nil)
    path = File.join(@folder, "film.html")
    Rostrum::Asobi::Screening.new(film: FILM, score:).save(path)
    JSON.parse(File.read(path)[/\.update\((\{.*\})\);$/, 1])
  end

  private def live
    ENV["ASOBI_LIVE"], before = "0", ENV.fetch("ASOBI_LIVE", nil)
    yield
  ensure
    ENV["ASOBI_LIVE"] = before
  end
end
