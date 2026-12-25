# Aizy

**Work with agents. Your way. A to Z.**

Aizy runs Claude Code sessions on your Mac and shows them all in one window: which are
working, which wait for you, and which are done. Each piece of work gets a git worktree of its
own, so several sessions can work on one project at once. A session is the real Claude Code,
with your own login and plan, and it keeps going when you close the window, when Aizy updates,
and when you walk away to another Mac, an iPhone or an iPad.

This repository is Aizy's Homebrew tap: the cask that installs it, and each release's download.
Aizy's source is not published.

The docs are at **[aizy.gsquared.app](https://aizy.gsquared.app)**.

## Install

You need an Apple silicon or Intel Mac on macOS 26 or later, [Claude Code](https://claude.com/claude-code)
installed and logged in, git, and [Homebrew](https://brew.sh).

```sh
brew install --cask gsquared-app/aizy/aizy
```

Homebrew first asks you to trust this tap's cask; answer `y`. If you installed Aizy before
Homebrew asked about trust, it refuses to load the cask until you run `brew trust --cask
gsquared-app/aizy/aizy` once.

That puts `Aizy.app` in your Applications folder and the `aizy` command on your PATH. Open Aizy:
it starts its service, which runs your sessions now and at each login, and asks before it adds
its hooks to Claude Code's settings. [Getting started](https://aizy.gsquared.app/getting-started/)
goes on from there.

## Updates

Aizy updates itself. It looks for a new release every hour, and at once with **Check for
Updates…** in its Aizy menu, and asks before it installs one. Running sessions carry on through
an update. `brew upgrade` leaves it alone, since Aizy does this itself.

To take Aizy out, `brew uninstall --cask aizy`; `brew uninstall --zap --cask aizy` also removes
its settings and saved state.

### From the private beta

If you installed Aizy from the beta's tap, `gsquared/aizy-beta`, Aizy moves itself to this
tap's releases when it updates. The next `brew update` then says that Aizy has moved here, with
the commands that move Homebrew's record of it too:

```sh
brew tap gsquared-app/aizy
brew trust gsquared-app/aizy/aizy
brew reinstall --cask aizy
```

Your sessions, settings and paired devices stay as they were.

## Betas

Before a large release, a few people try it first. A beta is a cask of its own, `aizy@beta`, and
an Aizy you installed with `aizy` is never offered one. When there is one, change to it with:

```sh
brew update
brew uninstall --cask aizy
brew install --cask gsquared-app/aizy/aizy@beta
```

Then open Aizy. Your sessions carry on, and your projects, settings and paired devices stay. Leave
out `--zap`, which removes them. A beta updates itself to each later beta, and then to the release
itself, after which you get ordinary releases again. Homebrew still knows it as `aizy@beta` then,
until you run:

```sh
brew update
brew trust --cask gsquared-app/aizy/aizy
brew migrate --cask aizy
```

To go back before that:

```sh
brew uninstall --cask aizy@beta
brew install --cask gsquared-app/aizy/aizy
```

Then open Aizy. Going back from a beta of 2.0.0 to 1.3.0 keeps your sessions, projects, settings and
paired devices. What 1.3.0 does not know is lost: questions that sessions asked you, runs, and which
shell your terminals start. Layouts you saved in 2.0.0, and how you arranged its panes and sidebar,
are not shown in 1.3.0.

## Ways of working

A way of working is a Claude Code plugin that tells Aizy which roles a session can have, what
each is for, and which model it runs on: you start one lead session, and it starts and watches
the rest. Aizy comes with two, an orchestrator for your todo list and an Epic Leader for one
larger piece of work. Three more, for security work, are published as their own repositories:

- **[aizy-red-team](https://github.com/gsquared-app/aizy-red-team)**: an authorized internal
  penetration test, with a lead that holds the rules of engagement, sweepers and hunters that
  test, and an arbiter that validates each finding.
- **[aizy-response](https://github.com/gsquared-app/aizy-response)**: a security incident
  investigation, with a commander, an investigator per data source, a timeline keeper and a
  challenger.
- **[aizy-remediation](https://github.com/gsquared-app/aizy-remediation)**: confirming, fixing
  and testing penetration-test findings, a fixer and a verifier per finding.

They need Aizy 2.0 or later, and none has been through a real engagement yet: read a way's roles
before you run it. Add one, turn it on for a project, and start its lead:

```sh
aizy plugin add https://github.com/gsquared-app/aizy-red-team.git
aizy project set <project> --way aizy-red-team
aizy session new <project> --role aizy-red-team:lead
```

`--way` sets every way the project has on, so this turns off any it has now, `aizy-orchestra`
included. To keep one, name it too: `--way aizy-orchestra --way aizy-red-team`.

[Security work as a team of Claudes](https://aizy.gsquared.app/security/) shows how you work with
each, and [Your own way of working](https://aizy.gsquared.app/ways-of-working/) how to write one.

## License

Aizy is free to use, and is not open source: see [LICENSE](LICENSE). The files of this tap
themselves, the cask and this README, are under the MIT License, as LICENSE says.
