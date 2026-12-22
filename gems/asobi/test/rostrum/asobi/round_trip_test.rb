# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "test_helper"

# A picture asobi's words make, read into Rostrum's pictures and written
# back, draws the same Canvas reel, to the byte.
class RoundTripTest < Minitest::Test
  Reader = Rostrum::Asobi::Reader
  Writer = Rostrum::Asobi::Writer

  def self.again(art) = Writer.art(Reader.picture(art))

  PICTURES = {
    "a rectangle, colored and moved" => -> { rect(width: 40, height: 20).colored("#12100d").move(right: 10, down: 5) },
    "a path, outlined" => -> { Asobi::Path.build { it.move(0, 0).line(10, 0).curve(10, 5, 5, 10, 0, 10).close }.outlined(:red, width: 7) },
    "words with a weight and a spacing" => -> { text("Ship it", font: "Avenir Next", size: 84, weight: 600, spacing: 0.75).colored("#f4efe4") },
    "words outlined under the same words" => -> { [text("Uh-oh!", size: 200).outlined("#12100d", width: 16), text("Uh-oh!", size: 200)].to_art.scale(1.6).rotate(-9) },
    "an image, clipped" => -> { image(Red::PATH, width: 40).clipped_by(rect(width: 30, height: 20)) },
    "a glow" => -> { text(">", font: "Menlo").shadowed(down: 0, blur: 5.6, color: :red, opacity: 1) },
    "a group faded as one" => -> { [rect, rect.move(right: 5)].to_art.opacity(0.25) },
    "a translucent color" => -> { rect.colored("rgba(196, 161, 255, 0.5)") },
    "nothing" => -> { [].to_art },
  }.freeze

  PICTURES.each do |name, picture|
    define_method(:"test_#{name.tr(' ,', '__')}_draws_the_same_reel") do
      art = instance_exec(&picture)

      assert_equal Asobi::Reel.of(art), Asobi::Reel.of(RoundTripTest.again(art))
    end
  end

  def test_a_rostrum_rectangle_away_from_the_origin_is_moved_there
    art = Writer.art(Rostrum::Rect.new(0.0, 0.0, 1920.0, 1080.0))

    assert_equal Asobi::Reel.of(rect(width: 1920, height: 1080).move(right: 960, down: 540)), Asobi::Reel.of(art)
  end

  def test_a_plain_look_goes_inside_the_move_as_asobis_words_put_it
    rostrum = Rostrum
    black = rostrum::Styled.new(rostrum::Look.new(fill: rostrum::Color::BLACK, opacity: 0.5), rostrum::Rect.new(0.0, 0.0, 1920.0, 1080.0))

    assert_equal rect(width: 1920, height: 1080).move(right: 960, down: 540).colored(:black).opacity(0.5).box(Asobi::IDENTITY), Writer.art(black).box(Asobi::IDENTITY)
    assert_kind_of Asobi::Transformed, Writer.art(black)
  end
end
