# Changelog

All notable changes to rostrum will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and rostrum adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2026-12-22

### Added

- Describe a film as plain values: a `Rostrum::Film` whose scene answers its picture `at` any time, made of rectangles, paths, words, and PNG images, with colors, opacity, shadows, and clips.
- Make a film into an H.264 video with its score, with `Rostrum::Print`, or one moment of it into an image file, with `Rostrum::Still`. Both run ffmpeg.
- Write a camera, as any object with a `shoot` method. The signatures declare the interfaces that a camera, a ruler, and a score meet.

[Unreleased]: https://github.com/setdef/Rostrum/compare/rostrum/v0.1.0...HEAD
[0.1.0]: https://github.com/setdef/Rostrum/releases/tag/rostrum/v0.1.0
