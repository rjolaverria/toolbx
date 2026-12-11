# @toolbx/mcp-gateway

## 0.2.0

### Minor Changes

- 5745d54: Update to the split MCP TypeScript SDK v2 packages. Keep the existing session-based stdio and Streamable HTTP protocol behavior, including namespaced tools, progressive disclosure, and OAuth. Existing OAuth credentials stay readable, and successful OAuth exchanges preserve the SDK's issuer binding. This update does not switch Toolbx to the sessionless 2026-07-28 wire protocol.

### Patch Changes

- 21f0ab1: Security: the Streamable HTTP gateway (`tlbx serve` in HTTP mode) now rejects requests whose
  `Host` header is not a loopback name on the bound port, and browser requests whose `Origin` is
  not that same loopback address. Previously a web page could reach the loopback-only listener
  through DNS rebinding (a hostname that resolves to 127.0.0.1) and call every tool behind the
  gateway, including OAuth-authenticated upstreams and custom tools. Non-browser MCP clients are
  unaffected.
- 6f636a8: Custom tools now run on Node 26. Node 26 removed `--experimental-transform-types`, so every
  custom tool call failed with "tool process exited without producing a result" (the child
  exited on `node: bad option`). The runner now passes that flag only where Node accepts it;
  on Node 26, which strips types natively but cannot transform them, the harness transpiles
  TypeScript tools with the bundled compiler, so tools using `enum`, `namespace` or parameter
  properties keep working.
- 6371f68: Refresh Zod, logging dependencies, and the custom-tool JSON Schema validator. The Zod
  floor is now 4.6.7 so consumer installs cannot resolve the affected 4.x releases. Keep
  the Toolbx Node version floor unchanged.
- 21f0ab1: Raise the `smol-toml` floor to `^1.9.1` in `@toolbx/core` so lockfiles cannot retain older versions with known advisories. The original MCP SDK floor is superseded by the v2 migration.
- Updated dependencies [21f0ab1]
- Updated dependencies [5745d54]
- Updated dependencies [6f636a8]
- Updated dependencies [6371f68]
- Updated dependencies [21f0ab1]
  - @toolbx/core@0.2.0
  - @toolbx/custom-tools@0.2.0

## 0.1.5

### Patch Changes

- e67ba2e: Add `repository`, `homepage`, and `bugs` metadata to every published package. npm
  validates `repository.url` against the provenance attestation at publish time, so the
  three library packages could not be published with provenance without it. Package
  code is unchanged.
- Updated dependencies [e67ba2e]
  - @toolbx/core@0.1.5
  - @toolbx/custom-tools@0.1.5

## 0.1.4

### Patch Changes

- a477090: Release infrastructure only — no functional change. Releases are now versioned with
  Changesets and published from CI using npm OIDC trusted publishing, so every package
  ships with a provenance attestation. Package code is identical to the previous release.
- Updated dependencies [a477090]
  - @toolbx/core@0.1.4
  - @toolbx/custom-tools@0.1.4

## 0.1.3

### Patch Changes

- 8c4d0b0: Release infrastructure only — no functional change. Releases are now versioned with
  Changesets and published from CI using npm OIDC trusted publishing, so every package
  ships with a provenance attestation. Package code is identical to the previous release.
- Updated dependencies [8c4d0b0]
  - @toolbx/core@0.1.3
  - @toolbx/custom-tools@0.1.3
