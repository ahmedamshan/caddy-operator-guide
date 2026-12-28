#!/usr/bin/env bash
# Runs the main procedures in this guide against a real copy of Caddy, and
# checks that the results and error messages match what the pages say.
#
# Usage: tests/test-docs.sh
# Needs: Linux x86-64, curl, tar, sha512sum, python3, and free ports 8080 and 2019.

set -uo pipefail

VERSION="${CADDY_VERSION:-2.11.9}"
WORK="$(mktemp -d)"
export HOME="$WORK/home"
mkdir -p "$HOME" "$WORK/bin"
export PATH="$WORK/bin:$PATH"
FAILED=0
OUT=""
CODE=0
OTHER=""

cleanup() {
  [ -n "$OTHER" ] && kill "$OTHER" 2>/dev/null
  # Stop only the copies of Caddy that this test started.
  pkill -f "^$WORK/bin/caddy run" 2>/dev/null
  rm -rf "$WORK"
}
trap cleanup EXIT

# Run a command, and save its output and exit code.
# Output goes to a file because a background Caddy keeps its output open.
run() {
  local file
  file="$(mktemp "$WORK/out.XXXXXX")"
  timeout 20 "$@" >"$file" 2>&1
  CODE=$?
  OUT="$(cat "$file")"
}
pass() { echo "PASS  $1"; }
fail() { echo "FAIL  $1"; echo "      exit code $CODE, output: ${OUT:0:600}"; FAILED=1; }
expect_code() { [ "$CODE" -eq "$2" ] && pass "$1" || fail "$1"; }
expect_text() { grep -qF -- "$2" <<<"$OUT" && pass "$1" || fail "$1"; }
page() { run curl -s -m 5 "http://localhost:8080${1:-/}"; }
status() { run curl -s -m 5 -o /dev/null -w '%{http_code} %{redirect_url}' "http://localhost:8080${1:-/}"; }
caddyfile() { printf ':8080 {\n\troot * %s\n\tfile_server\n}\n' "$1" > Caddyfile; }

if (exec 3<>/dev/tcp/127.0.0.1/8080) 2>/dev/null || (exec 3<>/dev/tcp/127.0.0.1/2019) 2>/dev/null; then
  echo "Port 8080 or 2019 is in use. Stop the other program, and then try again."
  exit 1
fi

echo "== Deploy: download, verify, and install"
cd "$WORK" || exit 1
BASE="https://github.com/caddyserver/caddy/releases/download/v$VERSION"
curl -sSfLO "$BASE/caddy_${VERSION}_linux_amd64.tar.gz" || exit 1
curl -sSfLO "$BASE/caddy_${VERSION}_checksums.txt" || exit 1
run sha512sum --check --ignore-missing "caddy_${VERSION}_checksums.txt"
expect_text "The checksum matches" "caddy_${VERSION}_linux_amd64.tar.gz: OK"
tar -xzf "caddy_${VERSION}_linux_amd64.tar.gz" -C "$WORK/bin" caddy
run caddy version
expect_text "The version is v$VERSION" "v$VERSION"

echo "== Deploy: create, start, change, and stop a site"
mkdir -p demo/site demo/site2 demo/empty && cd demo || exit 1
echo '<h1>Hello from Caddy</h1>' > site/index.html
echo '<h1>Version 2</h1>' > site2/index.html
caddyfile ./site
run caddy validate --config Caddyfile
expect_text "The Caddyfile is valid" "Valid configuration"
run caddy fmt Caddyfile
expect_code "The Caddyfile in the guide is formatted" 0
run caddy start --config Caddyfile
expect_text "Caddy starts in the background" "Successfully started Caddy"
page; expect_text "The home page loads" "Hello from Caddy"
echo '<h1>Edited page</h1>' > site/index.html
page; expect_text "A changed page is live without a reload" "Edited page"

echo "== Troubleshooting: changes don't appear"
caddyfile ./site2
page; expect_text "A changed Caddyfile isn't live before a reload" "Edited page"
run caddy reload --config Caddyfile
page; expect_text "A changed Caddyfile is live after a reload" "Version 2"

echo "== Troubleshooting: Caddy rejects the configuration"
sed -i 's/file_server/file_servr/' Caddyfile
run caddy reload --config Caddyfile
expect_text "A misspelled setting is reported" "Caddyfile:3: unrecognized directive: file_servr"
expect_code "A failed reload returns exit code 1" 1
page; expect_text "The site stays online after a failed reload" "Version 2"
printf ':8080 {\n\troot * ./site\n\tfile_server\n' > Caddyfile
run caddy validate --config Caddyfile
expect_text "A missing brace is reported" "syntax error: unexpected token 'file_server', expecting '}'"
caddyfile ./site; cp Caddyfile mysite.conf
run caddy validate --config mysite.conf
expect_text "Another file name is reported" "config is not valid JSON"
run caddy validate --adapter caddyfile --config mysite.conf
expect_text "The --adapter option fixes it" "Valid configuration"

echo "== Troubleshooting: the home page returns a 404 error"
caddyfile ./missing
run caddy validate --config Caddyfile
expect_text "A wrong folder still validates" "Valid configuration"
run caddy reload --config Caddyfile
status; expect_text "A wrong folder returns 404" "404"
caddyfile ./empty
run caddy reload --config Caddyfile
status; expect_text "A folder with no index.html returns 404" "404"
echo ok > empty/index.html
status; expect_text "Adding index.html fixes it without a reload" "200"

echo "== Troubleshooting: Caddy isn't running"
run caddy stop; expect_code "Caddy stops" 0
sleep 1
caddyfile ./site
run caddy reload --config Caddyfile
# The address is 127.0.0.1 or [::1], depending on the system.
expect_text "Reload reports connection refused" ":2019: connect: connection refused"
run caddy stop
expect_text "Stop reports connection refused" "connect: connection refused"
mkdir -p nothing && cd nothing || exit 1
run caddy reload
expect_text "A missing Caddyfile is reported" "no config file to load"
cd ..

echo "== Troubleshooting: the site switches between old and new content"
run caddy start --config Caddyfile
caddyfile ./site2
run caddy start --config Caddyfile
expect_code "A second copy starts without an error" 0
SEEN="$(for _ in $(seq 1 60); do curl -s -m 5 http://localhost:8080; done | sort -u | wc -l)"
OUT="different pages seen: $SEEN"
[ "$SEEN" -eq 2 ] && pass "Requests return both pages" || fail "Requests return both pages"
run caddy stop; sleep 1
run caddy stop; expect_code "Running stop once for each copy stops both" 0
sleep 1
run caddy stop; expect_code "Nothing is left to stop" 1

echo "== Troubleshooting: the port is already in use"
python3 -m http.server 8080 >/dev/null 2>&1 & OTHER=$!
sleep 1
run caddy start --config Caddyfile
expect_text "The port error is reported" "listen tcp :8080: bind: address already in use"
kill "$OTHER" 2>/dev/null; wait "$OTHER" 2>/dev/null; OTHER=""

echo "== Troubleshooting: permission denied"
if [ "$(id -u)" -ne 0 ] && [ "$(cat /proc/sys/net/ipv4/ip_unprivileged_port_start)" -gt 80 ]; then
  printf ':80 {\n\trespond hi\n}\n' > low.Caddyfile
  run caddy run --config low.Caddyfile
  expect_text "The permission error is reported" "listen tcp :80: bind: permission denied"
else
  echo "SKIP  This user is allowed to open port 80"
fi

echo "== Release notes: URLs that end in a slash"
mkdir -p spa/docs
echo MAIN > spa/index.html; echo DOCS > spa/docs/index.html; echo ABOUT > spa/about.html
spa() { printf ':8080 {\n\troot * ./spa\n%b\ttry_files %s\n\tfile_server\n}\n' "$2" "$1" > Caddyfile; }
spa '{path} /index.html' ''
run caddy start --config Caddyfile
page /about.html/; expect_text "/about.html/ shows the main page" MAIN
page /docs/; expect_text "/docs/ shows the main page" MAIN
spa '{path} {path}/ /index.html' ''
run caddy reload --config Caddyfile
page /docs/; expect_text "/docs/ shows the docs page when {path}/ is added" DOCS
spa '{path} /index.html' '\t@fileWithSlash path_regexp file ^(.+\\.html)/$\n\tredir @fileWithSlash {re.file.1} 308\n'
run caddy reload --config Caddyfile
status /about.html/; expect_text "The redirect sends /about.html/ to /about.html" "308 http://localhost:8080/about.html"
run caddy stop

echo
if [ "$FAILED" -eq 0 ]; then echo "All checks passed."; else echo "Some checks failed."; fi
exit "$FAILED"
