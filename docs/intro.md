---
slug: /
title: Caddy operator guide
sidebar_label: Overview
description: Learn how to deploy, operate, and troubleshoot the Caddy web server on Linux.
---

import HowCaddyWorks from '@site/src/diagrams/how-caddy-works.svg';

Caddy is an open-source web server that runs from a single file. This guide helps Linux administrators deploy Caddy, use its main commands, and fix common problems.

## Find what you need

| If you want to | Go to |
| --- | --- |
| Install Caddy and serve a website | [Deploy Caddy on Linux](deploy.md) |
| Look up a command, its options, or its output | [Command reference](commands.md) |
| Fix an error or unexpected behavior | [Troubleshooting](troubleshooting.md) |
| Check what a new version changes for you | [Release notes](release-notes.md) |

## How Caddy works

You describe your site in a text file called a **Caddyfile**. When Caddy starts, it reads the Caddyfile and keeps the settings in memory. To apply a change, you edit the Caddyfile and then reload it.

While Caddy runs, it also listens on `localhost:2019`. This address is called the **admin endpoint**. The `caddy reload` and `caddy stop` commands use it to reach the running server.

The diagram shows the two paths. The top path applies your settings, and the bottom path serves your website.

<div className="diagram" tabIndex={0} role="group" aria-label="Diagram: how Caddy works">
  <HowCaddyWorks role="img" aria-label="The caddy reload command sends the Caddyfile to the admin endpoint at localhost:2019. Caddy stores the settings in memory, and the web server uses them. A visitor sends a request to the web server on port 8080. The web server reads the website files and returns a page." />
</div>

## Tested version

The commands and error messages in this guide were tested with **Caddy v2.11.9** on **Ubuntu 24.04 (x86-64)**. An [automated test](https://github.com/ahmedamshan/caddy-operator-guide/blob/main/tests/test-docs.sh) repeats the main procedures and checks the results each time the guide changes.

:::note

This is an independent documentation sample. For the official documentation, see [caddyserver.com/docs](https://caddyserver.com/docs/).

:::
