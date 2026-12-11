![Metalama by PostSharp](https://raw.githubusercontent.com/metalama/.github/HEAD/images/metalama.svg)

# Metalama.Mcp

`Metalama.Mcp` is a local [Model Context Protocol](https://modelcontextprotocol.io) (MCP) server that lets AI coding agents
explore any C# project or solution by running C# queries over the Metalama code model and introspection API. It is
published on NuGet as the `Metalama.Mcp` .NET tool, whose command is `metalama-mcp`.

See [src/Metalama.Mcp/README.md](src/Metalama.Mcp/README.md), which is also the readme of the package, for installation and
usage, and the [documentation](https://doc.postsharp.net/metalama/preview/conceptual/introspection/mcp-server).

## Repository

This repository is a product of the Metalama family. It is versioned, built and released together with Metalama, and has
the same version numbers. Until Metalama 2027.0, the server was developed in the
[Metalama](https://github.com/metalama/Metalama) repository, under `Metalama.Introspection/src/Metalama.Mcp`; the history of
these files was kept.

| Directory | Content |
|---|---|
| `src/Metalama.Mcp` | The server. |
| `src/tests/Metalama.Mcp.Tests` | The unit and end-to-end tests. |
| `src/tests/FrogHattery`, `src/tests/MultiProjectSolution` | Projects that the tests load as workspaces. They are not part of the solution. |
| `eng` | The build, based on [PostSharp.Engineering](https://github.com/postsharp/PostSharp.Engineering). |

The server references the `Metalama.Framework.Workspaces` and `Metalama.Introspection.Navigation` packages, which are built
in the Metalama repository.

## Building

```powershell
./Build.ps1 build
./Build.ps1 test
```

The package is written to `artifacts/publish/private`, and to `artifacts/publish/public` by a public build.

## License

This repository is licensed under the [MIT license](LICENSE.md).
