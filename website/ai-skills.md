---
description: A free skill that teaches AI coding agents how to call external systems, handle failures and test callouts with Callout Lib.
---

# AI Skills

The `callout-lib` skill teaches AI coding agents, such as Claude Code, Cursor, Codex and GitHub Copilot, how to write and test callouts with Callout Lib.

## Copy

Copy the [`skills/callout-lib`](https://github.com/beyond-the-cloud-dev/callout-lib/tree/main/skills/callout-lib) folder to `.claude/skills` for Claude Code, or to `.agents/skills` for Cursor, Codex and GitHub Copilot.

## Install

Run this in the root folder of your Salesforce project. You need Node.js.

```bash
npx skills add beyond-the-cloud-dev/callout-lib
```

## Use

Ask your agent for a callout:

> Use callout-lib to get an exchange rate from `GET /rates/{currency}` in our rates API. It returns `{ "currency": "EUR", "rate": 1.08 }`. Return null when the currency is unknown. Add tests.

The agent usually loads the skill on its own, even if you don't name it. To make sure it always does, add this line to your `CLAUDE.md` or `AGENTS.md`:

```text
Use the callout-lib skill for every callout to an external system and its tests.
```

## Update

```bash
npx skills update
```
