## Security Policies

This project adheres to the security policies of its core maintainer, PostSharp Technologies. For more details, please visit [PostSharp Security Policies](https://www.postsharp.net/support/policies/security).

## Security Model

Metalama.Mcp runs the C# queries that an agent sends to it, so it executes arbitrary code by design, with the privileges of
the user who started it. MCP goes over stdio only. The only listening endpoint is the HTTPS server that shows html results,
which listens on the loopback interface only; `src/Metalama.Mcp/BannedSymbols.txt` bans the listening APIs everywhere else,
and the build enforces it with `Microsoft.CodeAnalysis.BannedApiAnalyzers`. See the Security section of
[src/Metalama.Mcp/README.md](src/Metalama.Mcp/README.md) for details.
