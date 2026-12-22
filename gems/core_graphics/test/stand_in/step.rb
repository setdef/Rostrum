# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# Stands in for Step, Apple's Objective-C APIs from Ruby, which runs only on a
# Mac: a module that keeps each call to a C function, by name and arguments,
# and answers the few whose answers the camera reads.
module StandInStep
  Matrix = Data.define(:a, :b, :c, :d, :tx, :ty)
  Data_ = Data.define(:bytes) do
    def read_bytes(count) = bytes * count
  end
  # A struct type: Step::CGRect[0, 0, 4, 2] is the struct's fields.
  Struct_ = Data.define(:name) do
    def [](*fields) = [name, *fields]
  end
  # An Objective-C class, answering its messages with what they were sent.
  Class_ = Data.define(:name) do
    def alloc = self
    def init_with_string(text, attributes:) = [name, text, attributes]
    def data_with_bytes(bytes, length:) = [name, bytes, length]
  end

  ANSWERS = {
CGBitmapContextGetData: Data_.new("\x7F".b),
CGContextGetCTM: Matrix.new(2.0, 0.0, 0.0, -2.0, 0.0, 4.0),
CTLineGetTypographicBounds: 30.0,
CTFontGetAscent: 9.3,
CTFontGetDescent: 2.4,
CTFontGetCapHeight: 6.5,
CTFontCopyFamilyName: ".AppleSystemUIFont",
CGBitmapContextGetBytesPerRow: 16,
CGBitmapContextGetHeight: 2,
}.freeze

  def self.new = Module.new do
    extend StandInStep
    %i[CGRect CGSize CGAffineTransform].each { const_set(it, Struct_.new(it)) }
    %i[NSData NSAttributedString].each { const_set(it, Class_.new(it)) }
    %i[
      KCGColorSpaceSRGB
      KCGImageAlphaPremultipliedLast
      KCGLineJoinRound
      KCGLineCapRound
      KCGInterpolationHigh
      KCTFontAttributeName
      KCTForegroundColorFromContextAttributeName
      KCTKernAttributeName
      KCTFontFamilyNameAttribute
      KCTFontTraitsAttribute
      KCTFontWeightTrait
      KCTFontUIFontSystem
].each { const_set(it, it) }
  end

  def calls = @calls ||= []

  def framework(name) = calls << [:framework, name]

  def method_missing(name, *arguments) = name.start_with?("CG", "CT") ? (calls << [name, *arguments]) && ANSWERS.fetch(name, name) : super

  def respond_to_missing?(name, all) = name.start_with?("CG", "CT") || super

  def named(name) = calls.select { it.first == name }
end
