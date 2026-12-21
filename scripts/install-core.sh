#!/usr/bin/env bash
# Fetch only the pinned private dependency. Never store credentials in git config.
set -euo pipefail
set +x
: "${LINKOTEQ_CORE_READ_TOKEN:?Missing Structural Core read credential}"
umask 077
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
slug=Linko-teq/linkoteq-structural-core
sha=$(node -p 'require("./package.json").dependencies["@linkoteq/structural-core"].split("#")[1]')
[[ $sha =~ ^[0-9a-f]{40}$ ]]
git init --quiet --bare "$work/core.git"
cat >"$work/askpass" <<'ASK'
#!/bin/sh
printf '%s\n' "$LINKOTEQ_CORE_READ_TOKEN"
ASK
chmod 700 "$work/askpass"
GIT_TERMINAL_PROMPT=0 GIT_ASKPASS="$work/askpass" git -C "$work/core.git" \
  -c credential.helper= -c http.followRedirects=false fetch --quiet --no-tags --depth=1 \
  "https://x-access-token@github.com/$slug.git" "$sha:refs/heads/pinned"
unset LINKOTEQ_CORE_READ_TOKEN
git -C "$work/core.git" symbolic-ref HEAD refs/heads/pinned
test "$(git -C "$work/core.git" rev-parse HEAD)" = "$sha"
# Use a local Git dependency to prevent npm from falling back to codeload or SSH.
cp package.json package-lock.json "$work/"
cleanup() {
  cp "$work/package.json" "$work/package-lock.json" .
  rm -rf -- "$work"
}
trap cleanup EXIT
node - "$work" "$sha" "$slug" <<'NODE'
const fs = require("node:fs");
const [dir, sha, slug] = process.argv.slice(2);
const key = "@linkoteq/structural-core";
const pkg = require("./package.json");
const lock = require("./package-lock.json");
const entry = lock.packages["node_modules/" + key];
const spec = "github:" + slug + "#" + sha;
if (pkg.dependencies[key] !== spec || lock.packages[""].dependencies[key] !== spec ||
    entry.resolved !== "git+ssh://git@github.com/" + slug + ".git#" + sha)
  throw Error("Core dependency and lockfile must agree");
pkg.dependencies[key] = lock.packages[""].dependencies[key] = entry.resolved =
  "git+file://" + dir + "/core.git#" + sha;
fs.writeFileSync("package.json", JSON.stringify(pkg));
fs.writeFileSync("package-lock.json", JSON.stringify(lock));
NODE
npm ci --no-audit --no-fund
