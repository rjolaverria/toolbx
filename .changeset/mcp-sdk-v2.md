---
'@toolbx/core': patch
'@toolbx/mcp-gateway': patch
---

Update to the split MCP TypeScript SDK v2 packages. Keep the existing session-based stdio and Streamable HTTP protocol behavior, including namespaced tools, progressive disclosure, and OAuth. Existing OAuth credentials stay readable, and successful OAuth exchanges preserve the SDK's issuer binding. This update does not switch Toolbx to the sessionless 2026-07-28 wire protocol.
