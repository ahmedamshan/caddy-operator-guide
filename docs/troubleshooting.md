---
title: Troubleshooting
description: Find the cause of common Caddy errors on Linux and fix them.
---

import FindTheProblem from '@site/src/diagrams/find-the-problem.svg';

Find your symptom in the table, and then follow the link to the fix. If you're not sure where to start, use the [diagram](#find-the-problem).

| What you see | Go to |
| --- | --- |
| Your Caddyfile change doesn't appear | [Changes don't appear](#changes-dont-appear) |
| The page changes when you refresh | [The site switches between old and new content](#site-switches) |
| `address already in use` | [The port is already in use](#port-in-use) |
| `connection refused` after `caddy reload` or `caddy stop` | [Caddy isn't running](#not-running) |
| `permission denied` when Caddy starts | [Permission denied on port 80 or 443](#permission-denied) |
| A 404 error on the home page | [The home page returns a 404 error](#home-page-404) |
| `unrecognized directive`, `syntax error`, or `not valid JSON` | [Caddy rejects the configuration](#rejected-configuration) |

## Before you start

Collect some basic information:

```bash
caddy version
caddy validate --config Caddyfile
pgrep -af "caddy run"
```

The last command lists each running copy of Caddy. Copies that you started with `caddy start` are also listed as `caddy run`.

In the Caddy log, each line has a `level`. Look for lines with `"level":"error"` first.

## Find the problem {#find-the-problem}

Start at the top, and stop at the first question that you answer with "No."

<div className="diagram" tabIndex={0} role="group" aria-label="Diagram: find the problem">
  <FindTheProblem role="img" aria-label="Four questions in order. 1: Is Caddy running? If not, start it, and look up any error message in the table. 2: Is only one copy running? If not, stop every copy, and then start one. 3: Does the home page load? If not, check the website folder. 4: Is the content up to date? If not, reload the Caddyfile." />
</div>

## Changes don't appear {#changes-dont-appear}

**Symptom:** You edited the Caddyfile, but the site hasn't changed.

**Cause:** Caddy reads the Caddyfile only when it starts or reloads.

**Fix:** Check the file, and then reload it:

```bash
caddy validate --config Caddyfile
caddy reload --config Caddyfile
```

**Confirm:** Request the page with `curl http://localhost:8080`. If the content still switches between the old and new versions, see the next section.

## The site switches between old and new content {#site-switches}

**Symptom:** Some requests return the old page, and others return the new one.

**Cause:** Two copies of Caddy are running. On Linux, both can use the same port without an error, and the system splits requests between them. This usually happens after someone runs `caddy start` twice.

**Fix:**

1. List the running copies:

   ```bash
   pgrep -af "caddy run"
   ```

   Two lines mean that two copies are running:

   ```text
   30257 caddy run --pingback 127.0.0.1:45401 --config Caddyfile
   30271 caddy run --pingback 127.0.0.1:41361 --config Caddyfile
   ```

2. Run `caddy stop` once for each copy. Each command stops only one.
3. Start Caddy once:

   ```bash
   caddy start --config Caddyfile
   ```

**Confirm:** Run `pgrep -af "caddy run"` again. It lists one copy.

**Prevent it:** To apply a change, use `caddy reload` instead of `caddy start`.

## The port is already in use {#port-in-use}

**Symptom:** Caddy doesn't start, and the log includes this error:

```text
listening on :8080: listen tcp :8080: bind: address already in use
```

**Cause:** Another program is using the port.

**Fix:**

1. Find the program:

   ```bash
   sudo lsof -nP -iTCP:8080 -sTCP:LISTEN
   ```

   The `COMMAND` and `PID` columns identify it:

   ```text
   COMMAND   PID USER   FD   TYPE DEVICE SIZE/OFF NODE NAME
   python3 30249 root    3u  IPv4   6597      0t0  TCP *:8080 (LISTEN)
   ```

2. Do one of the following:
   - If you don't need the program, stop it.
   - If you need it, change the port in your Caddyfile, for example from `:8080` to `:8081`.
3. Start Caddy again.

## Caddy isn't running {#not-running}

**Symptom:** `caddy reload` or `caddy stop` fails with this error:

```text
dial tcp 127.0.0.1:2019: connect: connection refused
```

On some systems, the address is `[::1]:2019` instead. It means the same thing.

**Cause:** These commands contact the running server at `localhost:2019`, and nothing answered. Usually, Caddy isn't running. You also see this error if you started the server with `caddy file-server`, which turns off the admin endpoint.

**Fix:**

- If Caddy isn't running, start it with `caddy start --config Caddyfile`.
- If you used `caddy file-server`, go to its terminal and press **Ctrl+C**.
- If your configuration uses a different admin address, add it to the command, for example `caddy reload --address localhost:2020`.

## Permission denied on port 80 or 443 {#permission-denied}

**Symptom:** Caddy doesn't start, and the log includes this error:

```text
listening on :80: listen tcp :80: bind: permission denied
```

**Cause:** By default, Linux doesn't let regular users open ports below 1024.

**Fix:** Give the Caddy program permission to use these ports:

```bash
sudo setcap cap_net_bind_service=+ep $(which caddy)
```

Then start Caddy again as your regular user.

:::note

Repeat this command each time you replace the Caddy program, such as after an upgrade.

:::

## The home page returns a 404 error {#home-page-404}

**Symptom:** The configuration is valid, but the home page returns `404 Not Found`.

**Cause:** Caddy can't find the page. The path after `root` is wrong, or the folder has no `index.html` file. The `caddy validate` command doesn't check for either problem.

**Fix:**

1. In your Caddyfile, find the path after `root`.
2. From the folder where you started Caddy, list the files at that path:

   ```bash
   ls ./site
   ```

3. Fix what you find:
   - If the folder doesn't exist, correct the path in the Caddyfile, and then run `caddy reload --config Caddyfile`.
   - If the folder has no `index.html` file, add one. You don't need to reload.

**Prevent it:** Use a full path, such as `/var/www/site`. A path that starts with `./` depends on the folder where you started Caddy.

## Caddy rejects the configuration {#rejected-configuration}

**Symptom:** `caddy validate`, `caddy start`, or `caddy reload` reports an error in the file.

If Caddy is already running, your site stays online. Caddy keeps the previous settings until you reload a file that works.

**Fix:** Find your error message:

| Error message | Cause | Fix |
| --- | --- | --- |
| `Caddyfile:3: unrecognized directive: file_servr` | A setting is misspelled. The number is the line to check. | Correct the spelling, in this case to `file_server`. |
| `syntax error: unexpected token 'file_server', expecting '}'` | A closing brace is missing. | Add `}` at the end of the site block. |
| `config is not valid JSON` | Caddy doesn't recognize the file as a Caddyfile because of its name. | Add `--adapter caddyfile` to the command. |
| `no config file to load` | You didn't give a file name, and the current folder has no Caddyfile. | Go to the right folder, or add `--config <path>`. |

**Confirm:** Run `caddy validate --config Caddyfile`. The last line is `Valid configuration`.

## Still stuck?

Run Caddy in the terminal so that you can watch the log while you repeat the problem:

```bash
caddy stop
caddy run --config Caddyfile
```

If you need more help, search or ask in the [Caddy community forum](https://caddy.community/). Include your Caddy version, your Caddyfile, and the full error message. Remove passwords and other private details first.
