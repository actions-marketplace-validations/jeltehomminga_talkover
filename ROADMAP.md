# Roadmap

What may come to TalkOver, without dates. Ideas and help are welcome: open an issue with the feature form.

## Done, not yet released

These are under `[Unreleased]` in [CHANGELOG.md](CHANGELOG.md):

- `talkover doctor`: checks whether the Mac, Xcode and the simulator are ready for a walk, and says what to fix.
- `schemaVersion` on every JSON line, with the form of a walk's lines in `schema/walk.schema.json`.
- A sound recording of a walk, so that you can hear what VoiceOver said next to the text.
- An Agent Skill, in a Claude Code plugin, for AI agents that run TalkOver.
- `talkover diff`: compares two walks and says which stops VoiceOver said differently, with a recipe for CI.
- CI on GitHub's macOS runners: the build and `ios/test-run.sh` on every change.
- A Homebrew formula, an `install.sh` and a workflow that makes a release from a tag, ready for the first release.
- A GitHub Action that walks and compares with a known-good walk, and a check that every commit of a pull request is signed off.

## Later, maybe

- Android: real TalkBack in the emulator, with the same JSON lines.
- An MCP server of TalkOver's own.
- The rotor, and adjustable controls.
- Walks on real devices.
- Walks of web pages in Mobile Safari: the words work today; the ring and `moved` do not yet.
- Headings in the tree dump: XCUITest does not give the header trait today.
- Smaller pictures, as JPEG.
- VoiceOver's ring on iPad.
- Why VoiceOver gets stuck on screens that scroll, and what a walk can do about it.
