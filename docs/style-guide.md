---
title: Style guide
description: The writing standards for the Caddy operator guide, with examples and the rules that are checked automatically.
---

Use these standards when you write or edit a page in this guide. They keep the pages consistent, so that readers can find an answer quickly and trust it.

For anything that this page doesn't cover, follow the [Google developer documentation style guide](https://developers.google.com/style).

## Audience

The readers are Linux administrators. They know how to use a terminal, but they might be new to Caddy. Many of them arrive with a problem to fix.

- Explain Caddy terms the first time that you use them.
- Don't explain basic Linux commands, such as `cd` and `ls`.
- Put the answer first, and the background after it.

## Voice

| Do this | Example |
| --- | --- |
| Speak to the reader as "you." | You can also open the page in a browser. |
| Use the present tense. | Caddy keeps the previous settings. |
| Say who or what does the action. | Caddy reads the Caddyfile when it starts. |
| Use contractions. | The file doesn't exist. |
| Keep sentences to 30 words or fewer. | Save the file, and then reload it. |

## Words {#words}

<!-- vale off -->

| Use | Don't use | Why |
| --- | --- | --- |
| Caddyfile | Caddy file, config file | It's the product's own term. |
| admin endpoint | admin API, admin socket | One term for one thing. |
| for example, that is | e.g., i.e. | Readers confuse the Latin abbreviations. |
| run, stop | execute, terminate | Shorter and more familiar. |
| use | utilize, leverage | Shorter and more familiar. |
| select | click on | It also works for keyboard and touch. |
| allowlist, blocklist | whitelist, blacklist | Clearer and more inclusive. |
| *(leave it out)* | simply, just, easy | It can make a reader who is stuck feel worse. |
| *(leave it out)* | please | Instructions don't need it. |

<!-- vale on -->

## Page types

Each page has one job. Use the parts in this order:

| Page type | The reader wants to | Parts |
| --- | --- | --- |
| Procedure | Complete a task | Goal, requirements, steps, a check that it worked, next steps |
| Reference | Look something up | Purpose, syntax, options, example, limits |
| Troubleshooting | Fix a problem | Symptom, cause, fix, and a check when the result isn't clear |
| Release note | Decide whether to act | Who is affected, what changed, what to do |

## Headings

- Use sentence case: "Deploy Caddy on Linux," not "Deploy Caddy On Linux."
- Start the title of a procedure with a verb, such as "Deploy."
- In troubleshooting pages, name the problem in the reader's words, such as "The port is already in use."

## Procedures

- Number the steps when the order matters. Use bullets when it doesn't.
- Give each step one task.
- Put the condition first: "If Caddy isn't running, start it."
- Show the result when the reader needs it to continue.
- Put a warning before the step that it applies to.

## Commands and code

- Test every command on the version that the [overview](intro.md) names.
- Put a command and its output in separate blocks, so that readers can copy the command.
- Show placeholders in angle brackets, such as `<path>`, and say what to replace them with.
- Copy error messages exactly. Readers search for them.
- Don't include the `$` prompt.

## Notes, tips, and warnings

| Type | Use it for |
| --- | --- |
| Note | A fact that some readers need |
| Tip | A faster or better way |
| Warning | Something that can cause data loss, downtime, or a security problem, or that is hard to notice |

Use no more than one in a row. If everything stands out, nothing does.

## Links

- Name the destination: "See [Troubleshooting](troubleshooting.md)."
- Link to a section when the reader needs only that section.
- Link to the official Caddy documentation instead of copying it.

## Tables and diagrams

- Use a table to compare items or look up a value. Use a list for everything else.
- Add a diagram only when it shows something that is hard to follow in text, such as a flow or a decision.
- Describe each diagram in its `aria-label`, so that people who use a screen reader get the same information.
- Don't rely on color alone to give information.
- Use the theme colors, so that the diagram works in light and dark mode.

## What's checked automatically

GitHub runs these checks on every change. The page is published only if all of them pass.

| Check | Tool |
| --- | --- |
| Word choice, voice, tense, headings, link text, and sentence length | [Vale rules](https://github.com/ahmedamshan/caddy-operator-guide/tree/main/.vale/styles/OperatorGuide) |
| Broken links and heading anchors | Docusaurus |
| Main procedures and error messages | [Automated test](https://github.com/ahmedamshan/caddy-operator-guide/blob/main/tests/test-docs.sh) |

A person still needs to check that the page is accurate, complete, and useful.

## Before you publish

- Does the first paragraph say what the page helps the reader do?
- Did you run every command that you added or changed?
- Can the reader tell whether each procedure worked?
- Do the diagrams have a text description?
- Is there anything that you can remove?
