# Releasing TalkOver

The steps for a maintainer, in order. A pushed tag `v<version>` makes the release: `.github/workflows/release.yml` builds a tarball of the tagged files, without `docs/`, `examples/*.m4a`, `.github/` and `packaging/`, with its `sha256`, and creates a GitHub Release with both files and the notes from that version's part of `CHANGELOG.md`. Homebrew and `install.sh` install from that tarball.

## Once, before the first release

1. Make the public repo `jeltehomminga/homebrew-tap` on GitHub, with a README and an empty `Formula/` folder. Homebrew finds it as `jeltehomminga/tap`.
2. Users then install with `brew install jeltehomminga/tap/talkover`. Homebrew 7 loads a formula from a tap outside Homebrew only once it is trusted, so they run `brew trust --formula jeltehomminga/tap/talkover` first; the README says so.
3. For the GitHub Marketplace, the owner accepts the GitHub Marketplace Developer Agreement once, with two-factor authentication on. The link to it shows next to the box in step 8 while it is not accepted.

## Each release

1. **Choose the version**, by [Semantic Versioning](https://semver.org/spec/v2.0.0.html). While TalkOver is below 1.0: a new feature or a fix raises the middle number when nothing breaks, as in `0.7.0`; a change that breaks scripts that read the lines also raises `schemaVersion`.
2. **`CHANGELOG.md`**: rename `## [Unreleased]` to `## [0.7.0] - YYYY-MM-DD` with today's date, and put a new, empty `## [Unreleased]` above it. At the bottom, the links that Keep a Changelog uses:

   ```markdown
   [Unreleased]: https://github.com/jeltehomminga/talkover/compare/v0.7.0...HEAD
   [0.7.0]: https://github.com/jeltehomminga/talkover/releases/tag/v0.7.0
   ```

   The first release links to its own page: `0.6.0` was never tagged, and a compare link needs a tag or a commit at both ends, so `[0.6.0]` stays without a link. From the second release on, a version compares with the one before it: `[0.8.0]: https://github.com/jeltehomminga/talkover/compare/v0.7.0...v0.8.0`.
3. **The runner's version**: `static let version` in `ios/TalkOverRunner/Run.swift`, which every `start` line prints. The workflow stops when it differs from the tag.
4. **Commit and push**: `git commit -s -m "TalkOver 0.7.0"`, push to `main`, and wait until CI passes.
5. **Tag and push the tag**:

   ```sh
   git tag -a v0.7.0 -m "TalkOver 0.7.0"
   git push origin v0.7.0
   ```

6. **Check the release**: the Release workflow passes, and the release has `talkover-0.7.0.tar.gz`, `talkover-0.7.0.tar.gz.sha256` and the notes. Try `bash install.sh --version v0.7.0`, then `talkover doctor`.
7. **Update the tap**: in `jeltehomminga/homebrew-tap`, `Formula/talkover.rb` is `packaging/homebrew/talkover.rb` with the new `url` and the `sha256` from the release's `.sha256` file (never one computed from a tarball made elsewhere: another git can compress it differently). Then:

   ```sh
   brew update && brew upgrade jeltehomminga/tap/talkover    # or brew install
   brew test jeltehomminga/tap/talkover
   brew audit --strict --online jeltehomminga/tap/talkover
   ```

   Commit and push the tap. Put the same `url` in `packaging/homebrew/talkover.rb` here, with the next commit.
8. **List the action on the GitHub Marketplace**: on GitHub, open the release, click the pencil (Edit), tick "Publish this Action to the GitHub Marketplace", keep the categories Continuous integration and Testing, and click "Update release". A release that `release.yml` makes is not listed by itself, so each release needs this. Do not use the "Draft a release" button that GitHub shows on the repo's page: it makes a new release. To take a version off the Marketplace, edit its release and untick the box.

The tap is updated by hand for now: two lines a release, and `brew test` runs before users get the new version. A workflow that does it would need a token that can write to the tap repo, kept as a secret; that is worth it once releases come often.
