---
'@toolbx/cli': patch
'@toolbx/core': patch
'@toolbx/custom-tools': patch
'@toolbx/mcp-gateway': patch
---

Raise the `smol-toml` floor to `^1.9.1` in `@toolbx/core` so lockfiles cannot retain older versions with known advisories. The original MCP SDK floor is superseded by the v2 migration.
