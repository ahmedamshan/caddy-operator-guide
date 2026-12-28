---
title: Command reference
sidebar_label: Commands
description: Syntax, options, and examples for the Caddy commands that administrators use most.
---

This page covers the ten commands that you need most often to operate Caddy. For every command and option, run `caddy help` or see the [official command line reference](https://caddyserver.com/docs/command-line).

## Summary

| Task | Command |
| --- | --- |
| Check a Caddyfile for mistakes | [`caddy validate`](#validate) |
| Fix the spacing in a Caddyfile | [`caddy fmt`](#fmt) |
| See the JSON that Caddy creates from a Caddyfile | [`caddy adapt`](#adapt) |
| Start Caddy in the background | [`caddy start`](#start) |
| Start Caddy in the current terminal | [`caddy run`](#run) |
| Apply a changed Caddyfile | [`caddy reload`](#reload) |
| Stop Caddy | [`caddy stop`](#stop) |
| Serve a folder without a Caddyfile | [`caddy file-server`](#file-server) |
| Show the installed version | [`caddy version`](#version) |
| List the installed modules | [`caddy list-modules`](#list-modules) |

## Conventions

- **Placeholders:** Replace text in angle brackets, such as `<path>`, with your own value.
- **Optional parts:** Square brackets, such as `[--force]`, show an option that you can leave out.
- **Default file:** If the current folder has a file named `Caddyfile`, you can leave out `--config`.
- **Other file names:** If the file name doesn't start or end with `Caddyfile`, add `--adapter caddyfile`.
- **Exit codes:** These commands return `0` when they succeed. When they fail, they return a different number, usually `1`. Scripts can use this to detect problems.

## Check and prepare a configuration

### `caddy validate` {#validate}

Checks a configuration for mistakes without starting the server.

```text
caddy validate [--config <path>] [--adapter <name>]
```

| Option | Description |
| --- | --- |
| `--config`, `-c` | The configuration file to check. |
| `--adapter`, `-a` | The format of the file. Use `caddyfile` when the file has another name. |

**Example**

```bash
caddy validate --config Caddyfile
```

When the file has no mistakes, the last line is `Valid configuration`.

:::note

This command doesn't check that your website folder exists. If the path after `root` is wrong, the file is still valid, but visitors see a 404 error.

:::

### `caddy fmt` {#fmt}

Fixes the indentation and spacing in a Caddyfile. By default, it prints the result and doesn't change the file.

```text
caddy fmt [--overwrite] [--diff] [<path>]
```

| Option | Description |
| --- | --- |
| `--overwrite`, `-w` | Saves the result to the file. |
| `--diff`, `-d` | Shows each changed line with `-` for the old version and `+` for the new version. |

**Example**

```bash
caddy fmt --overwrite Caddyfile
```

Without `--overwrite`, the command returns exit code `1` if the file needs formatting. You can use this to check formatting in an automated build.

### `caddy adapt` {#adapt}

Converts a Caddyfile to JSON, which is the format that Caddy uses internally. Use it to see exactly how Caddy reads your settings.

```text
caddy adapt [--config <path>] [--pretty] [--validate]
```

| Option | Description |
| --- | --- |
| `--pretty`, `-p` | Adds line breaks and indentation. |
| `--validate` | Also checks the result for mistakes. |

**Example**

```bash
caddy adapt --config Caddyfile --pretty
```

The result for the Caddyfile in [Deploy Caddy on Linux](deploy.md) starts like this:

```json
{
	"apps": {
		"http": {
			"servers": {
				"srv0": {
					"listen": [
						":8080"
					],
```

## Run the server

### `caddy start` {#start}

Starts Caddy in the background, so that you can keep using the terminal.

```text
caddy start [--config <path>] [--adapter <name>] [--watch]
```

| Option | Description |
| --- | --- |
| `--config`, `-c` | The configuration file to use. |
| `--adapter`, `-a` | The format of the file. |
| `--watch`, `-w` | Reloads the file each time you save it. Use this only for local development. |

**Example**

```bash
caddy start --config Caddyfile
```

The command finishes when the server is ready or when it can't start.

:::warning

Before you start Caddy, make sure that it isn't already running. On Linux, two copies can share a port, and visitors might see different content on each visit. See [The site switches between old and new content](troubleshooting.md#site-switches).

:::

### `caddy run` {#run}

Starts Caddy in the current terminal and shows its logs. To stop it, press **Ctrl+C**. Use this command to test a configuration or to investigate a problem.

```text
caddy run [--config <path>] [--adapter <name>] [--environ] [--watch]
```

| Option | Description |
| --- | --- |
| `--config`, `-c` | The configuration file to use. |
| `--adapter`, `-a` | The format of the file. |
| `--environ`, `-e` | Prints the environment variables before Caddy starts. |
| `--watch`, `-w` | Reloads the file each time you save it. Use this only for local development. |

**Example**

```bash
caddy run --config Caddyfile
```

### `caddy reload` {#reload}

Applies a changed configuration to the running server.

```text
caddy reload [--config <path>] [--adapter <name>] [--address <address>] [--force]
```

| Option | Description |
| --- | --- |
| `--config`, `-c` | The configuration file to apply. |
| `--adapter`, `-a` | The format of the file. |
| `--address` | The address of the admin endpoint, if it isn't `localhost:2019`. |
| `--force`, `-f` | Reloads even when the configuration hasn't changed. |

**Example**

```bash
caddy reload --config Caddyfile
```

If the new configuration has a mistake, the command reports an error and Caddy keeps the previous settings.

### `caddy stop` {#stop}

Stops a running copy of Caddy.

```text
caddy stop [--address <address>]
```

| Option | Description |
| --- | --- |
| `--address` | The address of the admin endpoint, if it isn't `localhost:2019`. |

**Example**

```bash
caddy stop
```

If Caddy isn't running, the error includes `connection refused`.

### `caddy file-server` {#file-server}

Serves a folder without a Caddyfile. Use it for quick tests and demos.

```text
caddy file-server [--root <path>] [--listen <address>] [--browse] [--access-log]
```

| Option | Description |
| --- | --- |
| `--root`, `-r` | The folder to serve. |
| `--listen`, `-l` | The address and port to use, such as `:9090`. |
| `--browse`, `-b` | Lists the files when a folder has no index page. |
| `--access-log`, `-a` | Logs each request. |

**Example**

```bash
caddy file-server --root ./site --listen :9090
```

:::note

This command turns off the admin endpoint, so `caddy reload` and `caddy stop` don't work with it. To stop the server, press **Ctrl+C**.

:::

## Get information

### `caddy version` {#version}

Shows the installed version. Include it when you report a problem.

```bash
caddy version
```

### `caddy list-modules` {#list-modules}

Lists the modules in your copy of Caddy. A module adds a feature, such as serving files.

```text
caddy list-modules [--skip-standard] [--versions] [--json]
```

| Option | Description |
| --- | --- |
| `--skip-standard`, `-s` | Hides the modules that come with Caddy, so that you see only the ones that were added. |
| `--versions` | Shows the version of each module. |
| `--json` | Prints the list as JSON. |

**Example**

```bash
caddy list-modules --skip-standard
```
