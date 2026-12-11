---
'@toolbx/core': patch
'@toolbx/custom-tools': patch
'@toolbx/mcp-gateway': patch
---

Refresh Zod, logging dependencies, and the custom-tool JSON Schema validator. The Zod
floor is now 4.6.7 so consumer installs cannot resolve the affected 4.x releases. Keep
the Toolbx Node version floor unchanged.
