# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require "json"
require "open3"
require "test_helper"

class AsobiFilmSongTest < Minitest::Test
  SCORED = Asobi::Reel.of(rect(4, 2)).merge("song" => { "id" => "0123456789ab", "src" => "data:audio/wav;base64,AAAA", "film" => true })

  def test_the_player_takes_a_films_score = assert_equal "ok", check(SCORED)

  def test_the_player_refuses_a_score_marked_any_other_way = assert_match(/bad film/, check(SCORED.merge("song" => SCORED["song"].merge("film" => "yes"))))

  def test_a_films_score_plays_once = assert_includes ::Asobi::Reel.player_js, "a.loop = !e.film;"

  def test_a_clicked_picture_keeps_to_its_playing_score = assert_in_delta 2.5, seconds_on("{ film: true, users: [me], el: { currentTime: 2.5 } }", 7.0)

  def test_a_clicked_picture_waits_for_its_score_to_start = assert_in_delta 0.0, seconds_on("{ film: true, users: [me], el: { currentTime: 0 } }", 0.3)

  def test_without_a_score_a_clicked_picture_keeps_the_pages_clock
    assert_in_delta 7.0, seconds_on("{ film: false, users: [me], el: { currentTime: 2.5 } }", 7.0)
    assert_in_delta 7.0, seconds_on("{ film: true, users: [], el: { currentTime: 2.5 } }", 7.0)
  end

  def test_a_score_that_cant_play_leaves_the_picture_on_the_pages_clock
    assert_in_delta 7.0, seconds_on("{ film: true, users: [me], el: { currentTime: 0 }, blocked: true }", 7.0)
    assert_in_delta 7.0, seconds_on("{ film: true, users: [me], el: null }", 7.0)
  end

  def test_a_score_that_ended_before_the_film_leaves_the_picture_on_the_pages_clock = assert_in_delta 7.0, seconds_on("{ film: true, users: [me], el: { currentTime: 1, ended: true } }", 7.0)

  private def check(reel)
    js = Asobi::Reel.inline_js(Asobi::Reel::PAINTER.first)
    node("#{js}\ntry { module.exports.reel(#{JSON.generate(reel)}); console.log('ok') } catch (e) { console.log(e.message) }")
  end

  private def seconds_on(song, since)
    run = "var me = {}; console.log(this.AsobiPlayer._internals.scoreSeconds({ s: #{song} }, me, #{since}))"
    node("#{Asobi::Reel.player_js}\n#{run}").to_f
  end

  private def node(js) = Open3.capture2("node", "-", stdin_data: js).first.strip
end
