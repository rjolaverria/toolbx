# Contributing to Toolbx

Thanks for hacking on Toolbx. This is a pnpm + Turborepo monorepo.

## Prerequisites

- **Node ≥ 22.7.0** (`.nvmrc` pins the version)
- **pnpm ≥ 10** — `corepack enable` then `corepack prepare pnpm@latest --activate`

## Getting set up

```bash
git clone https://github.com/rjolaverria/Toolbx.git
cd Toolbx
pnpm install
pnpm build        # Turbo-ordered build of all packages
```

Run the local CLI without installing it globally:

```bash
node apps/cli/dist/index.js --help
# or after `pnpm build`, link it:  pnpm --filter @toolbx/cli exec npm link
```

## Quality bar

Every change must pass the same gate CI runs:

```bash
pnpm typecheck
pnpm lint
pnpm format:check
pnpm test:run
pnpm test:integration
```

The pre-commit hook auto-fixes ESLint + Prettier on staged files — never bypass
it with `--no-verify`.

## Repository layout

```
apps/cli                  — Commander CLI, produces the tlbx binary (@toolbx/cli)
packages/core             — config, registry, proxy, disclosure, namespacing, auth
packages/mcp-gateway      — MCP protocol layer (downstream server + upstream client)
packages/custom-tools     — custom-tool importer + on-disk child-process sandbox
```

`@toolbx/core` is the shared heart and must not depend on CLI-specific concerns.
See [`CLAUDE.md`](./CLAUDE.md) for conventions (TypeScript config, code style,
namespacing).

## Packaging note

Toolbx publishes as four packages, not one bundle. The custom-tools sandbox
spawns a child-process harness and re-imports modules from disk, so the packages
must keep their real on-disk file layout — do not introduce a bundler that
inlines `@toolbx/custom-tools` into a single file. See
[`RELEASING.md`](./RELEASING.md) for how releases are cut.

After `pnpm build`, run `bash scripts/verify-workspace-tarballs.sh` on Linux
or macOS to install all four local tarballs in an isolated directory. This
checks rewritten workspace versions, the installed `tlbx` entry point, config
creation and validation, and importing a local custom tool. It does not publish
anything. npm may fetch third-party dependencies; the CLI smoke commands use no
external services. CI runs the same smoke on the advertised minimum Node version
and Node 26, building first with the contributor toolchain.
