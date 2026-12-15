# Changelog

All notable changes to TalkOver are written down here.

The form follows [Keep a Changelog 1.1.0](https://keepachangelog.com/en/1.1.0/), and TalkOver uses [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- The files of a public repo: a README that starts with what VoiceOver said, a walk of Apple's Settings app in `examples/settings/`, CONTRIBUTING.md with the Developer Certificate of Origin, CODE_OF_CONDUCT.md, SECURITY.md, MAINTAINERS.md, this changelog and ROADMAP.md.
- Issue forms for a bug, a feature and "VoiceOver said something odd", a pull request template, and `.github/labels.yml`.

## [0.6.0] - 2026-12-15

The first version on its own, taken out of an earlier project without its history.

### Added

- `ios/run.sh walk`: drives real VoiceOver through Apple's `XCUIVoiceOverService` and writes one JSON line per stop, with what VoiceOver said, whether it moved and the frame of its ring. The ring is found in a screenshot after every move, also next to iOS's Caption Panel. A walk ends when VoiceOver stays, repeats, is silent too often, or reaches `--max-moves`.
- `--pictures folder`: a walk keeps its screenshots as PNG files, one per stop, named in the line.
- `ios/run.sh audit`: Apple's accessibility audit, one call per kind, so that a kind that fails costs only itself.
- `ios/run.sh tree`: the accessibility tree as XCUITest sees it, through one snapshot.
- `ios/run.sh turn --orientation portrait|landscape`: turns the simulator, without an app.
- A lock per simulator, so that one run at a time works on it. `run.sh` waits up to 5 seconds for it and takes it before its checks.
- VoiceOver is off after every command, also after a stop or a crash.
- `ios/test-run.sh`: the checks without a simulator.
- The Apache License 2.0.
