# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require "open3"
require "test_helper"

class AsobiImageTest < Minitest::Test
  PATH = Red::PATH

  def test_an_image_is_as_big_as_its_file = assert_equal([4, 2], size(image(PATH)))

  def test_one_side_keeps_the_proportions = assert_equal([[40, 20], [40, 20]], [size(image(PATH, width: 40)), size(image(PATH, height: 20))])

  def test_both_sides_stretch = assert_equal([10, 20], size(image(PATH, width: 10, height: 20)))

  def test_a_pathname_names_a_file_too = assert_equal([4, 2], size(image(Pathname(PATH))))

  def test_an_image_can_be_arranged_and_moved
    assert_equal [8, 2], size(image(PATH).beside(image(PATH)))
    assert_kind_of Asobi::Motion, image(PATH).spin
  end

  def test_an_image_says_its_size = assert_equal ["#<Asobi::Image 4 x 2>"] * 2, [image(PATH).inspect, image(PATH).to_s]

  def test_image_is_private = assert_raises(NoMethodError) { 5.image(PATH) }

  def test_a_relative_name_starts_from_the_sketchs_folder
    sketch = File.join(File.dirname(PATH), "sketch.rb")
    File.write(sketch, "def red_from_a_sketch = image(\"red.png\")")
    load sketch

    assert_equal [4, 2], size(red_from_a_sketch)
  end

  def test_without_a_sketch_on_disk_a_name_starts_from_the_current_folder = Dir.chdir(File.dirname(PATH)) { assert_equal [4, 2], size(instance_eval("image('red.png')", "(sketch)", 1)) }

  def test_mistakes_are_explained
    assert_match(/can't find "no.png"/, assert_raises(ArgumentError) { image("no.png") }.message)
    assert_match(/only PNG/, assert_raises(ArgumentError) { image(File.expand_path(__FILE__)) }.message)
    assert_match(/name of a PNG/, assert_raises(ArgumentError) { image(nil) }.message)
    assert_match(/name of a PNG/, assert_raises(ArgumentError) { image(" ") }.message)
  end

  def test_svg = assert_match(%r{<image x="-2" y="-1" width="4" height="2" .*href="data:image/png;base64,}, image(PATH).to_svg)

  def test_the_data_form = assert_equal({ "shape" => "image", "x" => -2.0, "y" => -1.0, "width" => 4.0, "height" => 2.0 }, Asobi::Drawing.data(image(PATH)).except("src"))

  def test_a_reel_holds_an_image_once = assert_equal 1, Asobi::Reel.of(image(PATH).animate(1) { |picture, t| picture.move(right: t) }).to_s.scan("data:image/png").size

  def test_an_image_without_area_draws_nothing = assert_equal [], Asobi::Reel.of(image(PATH, width: 0.0001))["shapes"]

  def test_a_faded_image_is_faded_as_a_layer = assert_in_delta 0.5, Asobi::Reel.of(image(PATH).opacity(0.5))["scene"][1]["alpha"]

  def test_another_faded_shape_is_faded_as_asobi_fades_it = assert_equal ["draw", 0, 1], Asobi::Reel.of(rect.opacity(0.5))["scene"]

  def test_the_player_accepts_an_image = assert_equal("ok", check(Asobi::Reel.of(image(PATH))))

  def test_the_player_refuses_any_other_source
    reel = Asobi::Reel.of(image(PATH))
    ["https://example.com/a.png", "data:image/svg+xml;base64,AAAA", "data:image/png;base64,AA\"AA"].each do |src|
      assert_match(/bad value/, check(reel.merge("shapes" => [[*reel["shapes"][0][0..-2], src]])), src)
    end
  end

  private def size(picture) = [picture.width, picture.height]

  private def check(reel)
    js = Asobi::Reel.inline_js(Asobi::Reel::PAINTER.first)
    run = "try { module.exports.reel(#{JSON.generate(reel)}); console.log('ok') } catch (e) { console.log(e.message) }"
    Open3.capture2("node", "-", stdin_data: "#{js}\n#{run}").first.strip
  end
end
