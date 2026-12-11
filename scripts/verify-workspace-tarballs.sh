#!/usr/bin/env bash
# Smoke-test the packed workspace without publishing anything. Build first with
# the contributor toolchain; the CLI may then be exercised on another Node.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$WORK"/{packs,install,home,tmp}
touch "$WORK/empty.npmrc" "$WORK/empty-global.npmrc"

PACKAGES=(packages/core packages/custom-tools packages/mcp-gateway apps/cli)
TARBALLS=()
for package in "${PACKAGES[@]}"; do
  (
    cd "$ROOT/$package"
    pnpm pack --pack-destination "$WORK/packs"
  )
  manifest="$ROOT/$package/package.json"
  filename="$(node -e '
    const { name, version } = require(process.argv[1]);
    console.log(`${name.replace(/^@/, "").replace("/", "-")}-${version}.tgz`);
  ' "$manifest")"
  TARBALLS+=("$WORK/packs/$filename")
  tar -xOf "$WORK/packs/$filename" package/package.json > "$WORK/$filename.json"
done

node --input-type=module - "$WORK" "${TARBALLS[@]}" <<'JS'
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { basename, join } from 'node:path';

const [work, ...tarballs] = process.argv.slice(2);
const manifests = new Map(tarballs.map((file) => {
  const pkg = JSON.parse(readFileSync(join(work, basename(file) + '.json'), 'utf8'));
  return [pkg.name, pkg];
}));
const cli = manifests.get('@toolbx/cli');
assert.equal(cli.bin.tlbx, './dist/index.js');
for (const pkg of manifests.values()) {
  assert.equal(pkg.version, cli.version, `${pkg.name} is not in lockstep`);
  for (const [dependency, range] of Object.entries(pkg.dependencies ?? {})) {
    assert(!range.startsWith('workspace:'), `${pkg.name} packed an unresolved workspace ref`);
    if (manifests.has(dependency)) {
      assert.equal(range, `^${manifests.get(dependency).version}`, `${pkg.name} → ${dependency}`);
    }
  }
}
JS

# The four workspace packages come exclusively from local tarballs. npm can
# fetch ordinary third-party dependencies; never run install hooks, read npm
# credentials, or publish. The CLI commands below need no external services.
(
  cd "$WORK/install"
  printf '%s\n' '{"name":"toolbx-packed-smoke","version":"0.0.0","private":true}' > package.json
  env -u NPM_TOKEN -u NODE_AUTH_TOKEN npm install \
    --userconfig "$WORK/empty.npmrc" --globalconfig "$WORK/empty-global.npmrc" \
    --cache "$WORK/npm-cache" --engine-strict \
    --ignore-scripts --no-audit --no-fund --package-lock=false -- "${TARBALLS[@]}"
)

cli() {
  (
    cd "$WORK/install"
    env -i PATH="$PATH" HOME="$WORK/home" XDG_CONFIG_HOME="$WORK/home" \
      XDG_CACHE_HOME="$WORK/home" XDG_STATE_HOME="$WORK/home" TMPDIR="$WORK/tmp" \
      TOOLBX_CONFIG="$WORK/config.json" "$WORK/install/node_modules/.bin/tlbx" "$@"
  )
}

VERSION="$(node -p 'require(process.argv[1]).version' "$ROOT/apps/cli/package.json")"
[[ "$(cli --version)" == "$VERSION" ]]
cli init
test -f "$WORK/config.json"
cli config validate
cli tool import "$ROOT/apps/cli/test/integration/__fixtures__/greet-tool.ts" --yes
cli tool list --json | node --input-type=module -e '
  import assert from "node:assert/strict";
  import { readFileSync } from "node:fs";
  const [tool] = JSON.parse(readFileSync(0, "utf8"));
  assert.equal(tool?.exposedName, "personal__greet");
  assert.equal(tool?.enabled, false);
'
echo "Packed Toolbx $VERSION passed on Node $(node --version)"
