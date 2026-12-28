---
title: "Caddy v2.11.8 and v2.11.9: URLs that end in a slash"
sidebar_label: Release notes
description: Check whether the trailing slash changes in Caddy v2.11.8 and v2.11.9 affect your site, and update your configuration.
---

**Released:** November 2026

When Caddy looks for a matching file, it no longer accepts a file for a URL that ends in a slash. If your Caddyfile uses `try_files`, some links might open a different page after you upgrade.

## Are you affected?

Check your site if both of these are true:

- Your Caddyfile has a `try_files` line, such as `try_files {path} /index.html`. This is common for single-page apps.
- People use links with a slash after a file name, such as `/about.html/`, or links to a folder, such as `/docs/`.

The changes also apply to `php_fastcgi` and to `file` matchers, which look for files in the same way. The examples on this page cover `try_files` only, so test your own links if you use the others.

## What changed

The tables show what a visitor sees for each version. In both examples, the site has an `about.html` file and a `docs` folder with its own `index.html` file.

**With `try_files {path} /index.html`**

| URL | v2.11.7 | v2.11.8 | v2.11.9 |
| --- | --- | --- | --- |
| `/about.html/` | Redirects to `/about.html` | Main page | Main page |
| `/docs/` | Main page | Docs page | Main page |

**With `try_files {path} {path}/ /index.html`**

| URL | v2.11.7 | v2.11.8 | v2.11.9 |
| --- | --- | --- | --- |
| `/about.html/` | Redirects to `/about.html` | Main page | Main page |
| `/docs/` | Docs page | Docs page | Docs page |

The main page is the site's top-level `/index.html` file.

## What to do

1. **Upgrade to v2.11.9 instead of v2.11.8.** In v2.11.8, `/docs/` opens the folder's page even when your Caddyfile doesn't ask for it. Version 2.11.9 corrects this.

2. **If folders have their own pages, add `{path}/`.** This line gives the same result for folders in all three versions:

   ```text title="Caddyfile"
   try_files {path} {path}/ /index.html
   ```

3. **Correct links that have a slash after a file name.** For example, change `/about.html/` to `/about.html`.

4. **If you can't change every link, add a redirect.** Put these lines inside your site block:

   ```text title="Caddyfile"
   @fileWithSlash path_regexp file ^(.+\.html)/$
   redir @fileWithSlash {re.file.1} 308
   ```

   Visitors who open `/about.html/` then go to `/about.html`. The redirect removes anything after a `?` in the URL.

5. **Reload and test.** Replace the address with your own:

   ```bash
   caddy reload --config Caddyfile
   curl -I http://localhost:8080/about.html/
   ```

## Learn more

- [Change in v2.11.8: Don't match a regular file when the path ends with a slash (#8326)](https://github.com/caddyserver/caddy/pull/8326)
- [Change in v2.11.9: Match a folder only when the pattern ends with a slash (#8352)](https://github.com/caddyserver/caddy/pull/8352)
- [All Caddy releases](https://github.com/caddyserver/caddy/releases)
