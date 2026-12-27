---
description: A free skill that teaches AI coding agents how to call external systems, handle failures and test callouts with Callout Lib.
aside: false
pageClass: ai-skills-page
---

# AI Skills

Skills are short guides for AI coding agents, such as Claude Code, Cursor, Codex and GitHub Copilot. This skill tells your agent how to call external systems, handle failures and test callouts.

It is free and open source (MIT), like the library.

| Skill         | What it helps with                                                                                      | Source                                                                                     |
| ------------- | ------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------ |
| `callout-lib` | Writing APIs and endpoints, handling error status codes and timeouts, logging, org mocks and unit tests | [GitHub](https://github.com/beyond-the-cloud-dev/callout-lib/tree/main/skills/callout-lib) |

<llm-exclude>

<AiSkillExample />

</llm-exclude>

## Install

Run this in the root folder of your Salesforce project. You need Node.js.

```bash
npx skills add beyond-the-cloud-dev/callout-lib
```

The installer asks which agent you use and copies the files to the right folder.

You can also copy the `skills/callout-lib` folder by hand: to `.claude/skills` for Claude Code, or to `.agents/skills` for Cursor, Codex and GitHub Copilot.

The skill does not install Callout Lib itself. For that, see [Installation](/installation).

## Try it

Ask your agent for something like this:

> Get the exchange rate of a currency from our rates API. Return nothing when the currency is unknown. Add tests.

The agent loads the skill on its own. You don't need to name it.

## Update

```bash
npx skills update
```

## If your agent forgets the skill

Add this line to your `CLAUDE.md` or `AGENTS.md`:

```text
Use the callout-lib skill for every callout to an external system and its tests.
```

## Something wrong or missing?

Open an [issue](https://github.com/beyond-the-cloud-dev/callout-lib/issues) or a pull request.

Need help with your project? [Talk to us](https://beyondthecloud.dev/contact?utm_source=callout-lib&utm_medium=docs&utm_campaign=ai-skills).
