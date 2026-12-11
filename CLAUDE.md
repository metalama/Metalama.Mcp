# Claude Instructions for Metalama.Mcp

## Prerequisites

Before starting work:

1. **Check plugins**: Verify the `eng@postsharp-engineering` and `metalama-dev@postsharp-engineering` plugins from `PostSharp.Engineering.AISkills` are available and load their _skills_ now. If not, ask the user to install them — they contain essential git workflow, build system, and release management knowledge.

   **IMPORTANT**: For git operations (commit, PR, merge) or when asked to "start working on issue X", ALWAYS read the `eng` skill first to get correct conventions. Don't attempt commits or PRs without consulting it.

2. **Check branch**: Before making any modifications, verify you're on a feature branch (`topic/YYYY.N/XXXX-description`). If on `develop/*` or `release/*`, propose creating/switching to a topic branch first.

## Repository Layout

A single product, `Metalama.Mcp` (the `metalama-mcp` .NET tool), with a single solution, `Metalama.Mcp.sln`:

- `src/Metalama.Mcp`: the server. `README.md` there is the readme of the package; `.mcp/server.json` is its entry in the MCP registry.
- `src/tests/Metalama.Mcp.Tests`: xunit.v3 tests, including end-to-end tests that start the built server as a process.
- `src/tests/FrogHattery`, `src/tests/MultiProjectSolution`: workspaces that the tests load. They are not in the solution and are never built by it. Copies of them also live in the Metalama repository, for Metalama.LinqPad.Tests.
- `eng/src/Program.cs`: the product definition.

**Related repos** (in `..`):
- `Metalama`: provides `Metalama.Framework.Workspaces`, `Metalama.Introspection.Navigation` (shared with Metalama.LinqPad; Mcp uses its public API only, and only the tests may get `InternalsVisibleTo`) and the Roslyn version (`RoslynMaxVersion`, exported by the Metalama product).
- `PostSharp.Engineering`: build orchestration SDK.
- `Metalama.Documentation`: conceptual documentation, including the MCP server article.

A change that needs a new API of `Metalama.Introspection.Navigation` is made in the Metalama repository first, and consumed here with `Build.ps1 dependencies set local Metalama`.

## Versioning

The product is in lockstep with Metalama: same version numbers, bumped and released through Metalama.Consolidated. Do not bump it on its own.

## MCP Registry

The server is `io.github.metalama/metalama-mcp` in the official MCP Registry, an upstream source for other directories, such as the GitHub MCP Registry. The registry verifies the package through the `<!-- mcp-name: io.github.metalama/metalama-mcp -->` line of `src/Metalama.Mcp/README.md`: never remove it. `.mcp/server.json` follows the current schema of the registry, and its `registryBaseUrl` must be `https://api.nuget.org/v3/index.json`, or the publication is rejected.

The deployment does not publish to the registry yet. After a release is on nuget.org, an Owner of the `metalama` GitHub organization runs `eng/Publish-McpRegistry.ps1 -Version <version>`. It needs `mcp-publisher`; see the script header.

## Building and Testing

- `Build.ps1 build` builds and packs; the package is in `artifacts/publish/private` (`artifacts/publish/public` for a public build).
- `Build.ps1 test` does a clean rebuild and runs the tests. After a build, run the tests with `dotnet test src/tests/Metalama.Mcp.Tests --no-build`.
- The end-to-end tests start `src/Metalama.Mcp/bin/<Configuration>/net10.0/metalama-mcp.dll`, so build the server before running them from an IDE.

### Restore failures on NU1603

`error NU1603` at restore means the local artifacts of a dependency are older than the version this repository asks for. Never suppress it. Run `Build.ps1 dependencies update`, then `Build.ps1 prepare` to regenerate `nuget.config`.

## Security

The server runs arbitrary code by design. MCP goes over stdio only; the only listening endpoint is the loopback HTTPS result server in `Supervisor/ResultServer.cs`. `BannedSymbols.txt` bans the listening APIs everywhere else; do not work around it. See the Security section of `src/Metalama.Mcp/README.md`.

## Conventions

- **Never sign commits.** GitHub comments, issues, and PRs are signed `— Claude for <user-name>`.
- In tests, never use hardcoded delays; use barriers, `TaskCompletionSource`, or sync points.
- When adding a package reference, also add the `PackageVersion` to `Directory.Packages.props`.
