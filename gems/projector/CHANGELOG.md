# Changelog

All notable changes to rostrum-projector will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and rostrum-projector adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2026-12-22

### Added

- Give a film a command with `Rostrum::Projector`: it shows the film in asobi's live view while you edit it, and with `--render` writes the score, a page, and a video.
- Choose the camera that shoots the video with `--camera`: `asobi`, `core_graphics`, or one that your film's code adds.
- Write the video with a camera that another program holds, such as a Lota game, with `Projector#render`.

[Unreleased]: https://github.com/setdef/Rostrum/compare/rostrum-projector/v0.1.0...HEAD
[0.1.0]: https://github.com/setdef/Rostrum/releases/tag/rostrum-projector/v0.1.0
