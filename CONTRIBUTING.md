# Contributing to TalkOver

Thank you for helping. A fix, a test, a clearer sentence in the docs, or a report of something odd that VoiceOver said: all of it helps.

## Build and test

You need macOS with Xcode 27.2. The checks need no simulator:

```sh
ios/test-run.sh
```

It takes under a minute. It checks how the ring and the end of a walk are found, on drawn pictures, the form of the JSON lines, and `run.sh` with fakes of Xcode's commands. Run it before every pull request, and paste its last lines into the pull request.

A real walk needs a booted simulator with iOS 27.2: see the quick start in the [README](README.md#quick-start). The first run builds the runner into `ios/build/`, which is not in git.

## Sign off your commits

TalkOver uses the [Developer Certificate of Origin 1.1](https://developercertificate.org/). By signing off a commit, you say that you wrote it, or have the right to send it, under the project's licence. Sign off with `-s`:

```sh
git commit -s -m "What the commit changes"
```

This adds a line with your name and e-mail address to the commit message:

```
Signed-off-by: Your Name <your e-mail address>
```

Every commit in a pull request needs this line. To add it to commits you already made: `git rebase --signoff main`. You may use your GitHub noreply address.

## Your contribution and the licence

TalkOver is under the [Apache License 2.0](LICENSE). What you send comes in under the same licence as the project goes out, as section 5 of the licence says: a contribution you send on purpose for inclusion is under the terms of the licence, without further terms, unless you clearly say otherwise.

## When VoiceOver said something odd

Open an issue with the form "VoiceOver said something odd". Give the iOS and Xcode versions, the app or a small example that shows it, what you expected VoiceOver to say, and the JSON lines of the walk. Remove private data from the lines and pictures first: names, addresses, account numbers, anything from a real user.

A walk writes what VoiceOver said and does not judge it. So tell us what you expected, and why.

## Changes to the docs

The docs are for everyone, also for people who use a screen reader:

- Every picture has alt text that says what the picture shows.
- Headings are real headings (`#`, `##`, `###`), one level at a time, never bold text in their place.
- Links say where they go: not "click here".
- No moving pictures, and no sound that plays by itself.
- Plain words and short sentences.

## What CI checks

GitHub checks every pull request and every push to `main` ([`ci.yml`](.github/workflows/ci.yml)): the runner builds with Xcode 27.2, `ios/test-run.sh` passes, and the docs site builds, its recorded walks fit the schema, and axe finds no problems on its pages. A pull request is merged only when these checks are green. A real walk of Settings with VoiceOver runs only when a maintainer starts it by hand.

## Pull requests

Keep a pull request to one change. Say what changed and why, paste the last lines of `ios/test-run.sh`, and sign off every commit. If the pull request changes what a command prints, update the docs and [CHANGELOG.md](CHANGELOG.md) too.

Everyone here follows the [code of conduct](CODE_OF_CONDUCT.md). Security problems go through [SECURITY.md](SECURITY.md), not through an issue.
