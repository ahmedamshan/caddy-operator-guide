# Caddy operator guide

A documentation sample that shows how to deploy, operate, and troubleshoot the [Caddy](https://caddyserver.com) web server on Linux. It's built with [Docusaurus](https://docusaurus.io) and published with GitHub Actions.

**Read the guide:** https://ahmedamshan.github.io/caddy-operator-guide/

## What's in the guide

| Page | Type |
| --- | --- |
| [Deploy Caddy on Linux](docs/deploy.md) | Deployment procedure |
| [Command reference](docs/commands.md) | CLI reference |
| [Troubleshooting](docs/troubleshooting.md) | Runbook |
| [Release notes](docs/release-notes.md) | User-focused release note |

## How the content is checked

Each push to `main` starts a [workflow](.github/workflows/deploy.yml) with three jobs:

1. **Test the documented commands.** [`tests/test-docs.sh`](tests/test-docs.sh) downloads Caddy, runs the main procedures, causes the errors on purpose, and compares the results with the guide.
2. **Build the site.** The build fails if a link or a heading anchor is broken.
3. **Publish.** The site goes to GitHub Pages only if the first two jobs pass.

Pull requests run the first two jobs without publishing.

## Work on the guide

You need [Node.js](https://nodejs.org) 20 or later.

```bash
npm install
npm start
```

To run the command tests, use Linux on an x86-64 computer, or Windows Subsystem for Linux (WSL):

```bash
tests/test-docs.sh
```

To test a newer version of Caddy, set `CADDY_VERSION`:

```bash
CADDY_VERSION=2.11.9 tests/test-docs.sh
```

## About

Created by [Ahmed Amshan](https://github.com/ahmedamshan/technical-writer-ahmed/wiki), senior technical writer. This project isn't affiliated with the Caddy project.
