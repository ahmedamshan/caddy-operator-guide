---
title: Deploy Caddy on Linux
sidebar_label: Deploy Caddy
description: Download and verify Caddy, serve a website on port 8080, update it without downtime, and stop the server.
---

Install Caddy and use it to serve a small website on your own computer. The site uses port 8080, so it doesn't need a domain name.

**Time to complete:** about 10 minutes

## Before you begin

Make sure that you have the following:

- A 64-bit Linux system with an Intel or AMD processor (x86-64)
- Permission to run commands with `sudo`
- The `curl`, `tar`, and `sha512sum` commands
- Nothing else running on port 8080

## Step 1: Download and verify Caddy

1. Create a folder for the download, and then go to it:

   ```bash
   mkdir -p ~/caddy-download
   cd ~/caddy-download
   ```

2. Download Caddy and its checksum file:

   ```bash
   VERSION=2.11.9
   BASE=https://github.com/caddyserver/caddy/releases/download/v$VERSION
   curl -fLO $BASE/caddy_${VERSION}_linux_amd64.tar.gz
   curl -fLO $BASE/caddy_${VERSION}_checksums.txt
   ```

3. Check that the download is complete and unchanged:

   ```bash
   sha512sum --check --ignore-missing caddy_${VERSION}_checksums.txt
   ```

   The result ends with `OK`:

   ```text
   caddy_2.11.9_linux_amd64.tar.gz: OK
   ```

:::warning

If the result says `FAILED`, don't install the file. Delete it, and then download it again.

:::

## Step 2: Install Caddy

1. Extract the program, and then move it to a folder that's on your path:

   ```bash
   tar -xzf caddy_${VERSION}_linux_amd64.tar.gz caddy
   sudo mv caddy /usr/local/bin/
   ```

2. Confirm that Caddy runs:

   ```bash
   caddy version
   ```

   The result starts with the version number, `v2.11.9`.

## Step 3: Create a website

1. Create a project folder with a home page:

   ```bash
   mkdir -p ~/caddy-demo/site
   cd ~/caddy-demo
   echo '<h1>Hello from Caddy</h1>' > site/index.html
   ```

2. In the `caddy-demo` folder, create a text file named `Caddyfile`, with no file extension. Add the following content:

   ```text title="Caddyfile"
   :8080 {
   	root * ./site
   	file_server
   }
   ```

   | Line | What it does |
   | --- | --- |
   | `:8080` | Listens on port 8080. |
   | `root * ./site` | Looks for files in the `site` folder. The `*` applies the setting to all requests. |
   | `file_server` | Sends the files to visitors. |

3. Check the file for mistakes:

   ```bash
   caddy validate --config Caddyfile
   ```

   Caddy prints a few log lines, and then `Valid configuration`.

:::tip

If you see `Caddyfile input is not formatted`, the file still works. To fix the spacing, run `caddy fmt --overwrite Caddyfile`.

:::

## Step 4: Start Caddy

:::warning

Run `caddy start` only once. On Linux, a second copy can start on the same port without an error. See [The site switches between old and new content](troubleshooting.md#site-switches).

:::

Start Caddy in the background:

```bash
caddy start --config Caddyfile
```

Caddy prints several log lines. Look for this message:

```text
Successfully started Caddy (pid=28450) - Caddy is running in the background
```

Your `pid` number is different. The warnings that HTTP/2 and HTTP/3 were skipped are expected, because this site doesn't use HTTPS.

## Step 5: Confirm that the site works

Request the home page:

```bash
curl http://localhost:8080
```

You see the page that you created:

```html
<h1>Hello from Caddy</h1>
```

You can also open `http://localhost:8080` in a browser.

## Step 6: Change the site

How you apply a change depends on what you edit:

- **Website files**, such as `site/index.html`: Save the file. The change is live right away.
- **The Caddyfile**: Save the file, check it, and then reload it:

  ```bash
  caddy validate --config Caddyfile
  caddy reload --config Caddyfile
  ```

If the new Caddyfile has a mistake, `caddy reload` reports an error and Caddy keeps running with the previous settings.

## Step 7: Stop Caddy

```bash
caddy stop
```

To confirm that Caddy stopped, request the page again. The `curl` command can't connect.

## Move to a public server

This procedure is for local testing. Before you host a public website, plan these changes:

- **Run Caddy as a service.** A service starts again after a restart, but `caddy start` doesn't. The Caddy project provides service files for systemd. See [Keep Caddy running](https://caddyserver.com/docs/running).
- **Use your domain name.** In the Caddyfile, replace `:8080` with your domain, such as `example.com`. Caddy then gets and renews an HTTPS certificate for you. See [Automatic HTTPS](https://caddyserver.com/docs/automatic-https).
- **Allow ports 80 and 443.** Linux usually blocks regular users from these ports. See [Permission denied on port 80 or 443](troubleshooting.md#permission-denied).

## Next steps

- [Look up Caddy commands](commands.md)
- [Fix common problems](troubleshooting.md)
