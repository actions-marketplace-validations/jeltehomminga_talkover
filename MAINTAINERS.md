# Maintainers

The people who review and merge changes to TalkOver and make its releases.

| Name | GitHub |
|---|---|
| Jelte Homminga | [@jeltehomminga](https://github.com/jeltehomminga) |

To reach a maintainer, open an issue on GitHub with the form that fits best. A security problem goes through [SECURITY.md](SECURITY.md), and a problem with someone's behaviour through the [code of conduct](CODE_OF_CONDUCT.md).

## What runs by itself

| What | When | File |
|---|---|---|
| Labels by folder on open pull requests | every hour | [`labeler.yml`](.github/workflows/labeler.yml), [`labeler.yml`](.github/labeler.yml) |
| A reminder on issues with `needs-info`, closed 7 days later | 14 days without an answer | [`stale.yml`](.github/workflows/stale.yml) |
| Thanks on a person's first issue | a new issue | [`greeting.yml`](.github/workflows/greeting.yml) |
| One pull request per week for npm in `docs/`, one for GitHub Actions | weekly | [`dependabot.yml`](.github/dependabot.yml) |
| A review by Gemini Code Assist | every pull request | [`.gemini/`](.gemini/styleguide.md) |
| Claude Code | only when a maintainer writes `@claude` | [`claude.yml`](.github/workflows/claude.yml) |

Nothing here merges, and nothing closes an issue without `needs-info` or any pull request. The labels these files use are in [`labels.yml`](.github/labels.yml).

## Triage, once a week, 30 minutes

1. **New issues** (10 minutes): [`is:issue is:open label:needs-triage`](https://github.com/jeltehomminga/talkover/issues?q=is%3Aissue+is%3Aopen+label%3Aneeds-triage). For each, take `needs-triage` away and do one of these: keep it with `bug`, `feature` or `voiceover-output`; add `needs-info` and the reply "Missing doctor output" or a question of your own; move a question to Discussions with "A question for Discussions"; or close it with "Out of scope".
2. **Answers** (5 minutes): [`is:issue is:open label:needs-info sort:updated-desc`](https://github.com/jeltehomminga/talkover/issues?q=is%3Aissue+is%3Aopen+label%3Aneeds-info+sort%3Aupdated-desc). Where the answer came, take `needs-info` away. An answer after the reminder brings the issue back to `needs-triage` by itself.
3. **Pull requests** (10 minutes): [`is:pr is:open`](https://github.com/jeltehomminga/talkover/pulls?q=is%3Apr+is%3Aopen). Review only green ones with every commit signed off; a missing sign-off gets "Needs a sign-off", red checks get no review yet. Read Gemini's comments as advice. Merge with "Thanks, merged", and add a line under `[Unreleased]` in `CHANGELOG.md` if the pull request did not.
4. **Dependabot** (3 minutes): [`is:pr is:open label:dependencies`](https://github.com/jeltehomminga/talkover/pulls?q=is%3Apr+is%3Aopen+label%3Adependencies). Green: merge. Red: look at what broke, or close it and wait for the next week.
5. **One good first issue** (2 minutes): when there are fewer than three open, label a small, clear issue `good first issue`, with the file to start in and how to check the change.

## Saved replies

Save these once under GitHub's **Settings**, **Saved replies**; then they are one click away in every comment box.

**Missing doctor output**

> Thank you for the report. To find out where this comes from, I need the output of `bin/talkover doctor --udid <udid>`, run with the simulator you used. Please paste all its lines here, with private data removed. Until then this issue has the label `needs-info`; without an answer it closes itself after three weeks, and it can be opened again at any time.

**A question for Discussions**

> Thank you for asking. Issues are for bugs and features, so I am moving this to [GitHub Discussions](https://github.com/jeltehomminga/talkover/discussions), where other people who use TalkOver can see the answer too.

**Out of scope**

> Thank you for the idea. It does not fit TalkOver: TalkOver drives VoiceOver and writes down what it says, and leaves judging the app to other tools. [ROADMAP.md](https://github.com/jeltehomminga/talkover/blob/main/ROADMAP.md) shows what is planned. I am closing this; if I misread what you need, say so here.

**Thanks, merged**

> Merged, thank you! It goes out with the next release, and [CHANGELOG.md](https://github.com/jeltehomminga/talkover/blob/main/CHANGELOG.md) lists it under `[Unreleased]` until then.

**Needs a sign-off**

> Thank you for the pull request. Every commit needs a sign-off line, as [CONTRIBUTING.md](https://github.com/jeltehomminga/talkover/blob/main/CONTRIBUTING.md#sign-off-your-commits) says. To add it to the commits you already made: `git rebase --signoff main`, then `git push --force-with-lease`. I will review it when the line is there.
