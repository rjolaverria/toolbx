# @toolbx/mcp-gateway

MCP protocol layer for [**Toolbx**](https://github.com/rjolaverria/Toolbx), a local MCP gateway that lets you configure your MCP servers once and connect every MCP client to one place.

This package wraps the [MCP TypeScript SDK v2](https://github.com/modelcontextprotocol/typescript-sdk) and implements Toolbx as both an **MCP server** (for downstream clients like Claude, Codex, and OpenCode) and an **MCP client** (for upstream servers like Jira, GitHub, and Linear). It builds on [`@toolbx/core`](https://www.npmjs.com/package/@toolbx/core) for config, the server registry, namespacing, and auth.

> **Internal building block.** Most people should install [`@toolbx/cli`](https://www.npmjs.com/package/@toolbx/cli) and run the `tlbx` binary rather than depending on this package directly. Its API is not yet stable.

## Protocol compatibility

The v2 SDK package version is separate from the protocol revision negotiated on the wire. Toolbx uses the SDK's existing initialize-based protocol for both sides of the gateway, over stdio and Streamable HTTP. It continues to negotiate supported older revisions, including `2025-11-25` and `2025-06-18`.

The gateway does not currently target endpoints that only support the `2026-07-28` protocol. That revision changes the lifecycle, HTTP session model, and notification delivery. Enabling it requires a separate design for progressive disclosure: revealed tools currently belong to a single downstream session, and must never carry over to an unrelated caller.

## Learn more

- [GitHub repository](https://github.com/rjolaverria/Toolbx)
- [`@toolbx/cli`](https://www.npmjs.com/package/@toolbx/cli) — the user-facing Toolbx CLI.

## License

[MIT](https://github.com/rjolaverria/Toolbx/blob/main/LICENSE) © 2026 rjolaverria
