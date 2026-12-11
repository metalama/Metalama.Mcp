![Metalama by PostSharp](https://raw.githubusercontent.com/metalama/.github/HEAD/images/metalama.svg)

# Metalama.Mcp

`Metalama.Mcp` is a local [Model Context Protocol](https://modelcontextprotocol.io) (MCP) server that lets AI coding agents
explore any C# project or solution by running C# queries over the Metalama code model and introspection API. It is
published on NuGet as the `Metalama.Mcp` .NET tool, whose command is `metalama-mcp`.

The server requires the .NET 10 SDK or later. See [src/Metalama.Mcp/README.md](src/Metalama.Mcp/README.md), which is also the
readme of the package, for the options, tools, security and telemetry of the server, and the
[documentation](https://doc.postsharp.net/metalama/preview/conceptual/introspection/mcp-server).

Its name in the [MCP Registry](https://registry.modelcontextprotocol.io) is `io.github.metalama/metalama-mcp`.

## Installation

The server is the `Metalama.Mcp` package on NuGet. MCP clients start it with `dnx`, which comes with the .NET 10 SDK and
downloads the package on first use. The `--yes` option of `dnx` accepts the download without a prompt, which an MCP client
cannot answer.

While Metalama 2027.0 is in preview, only prerelease versions of the package exist, and `dnx` ignores them by default. Until
the stable release, add `--prerelease` after `Metalama.Mcp` in each of the configurations below.

Options of the server go after `--`, for example `dnx Metalama.Mcp --yes -- --no-http`.

### Claude Code

```
claude mcp add metalama -- dnx Metalama.Mcp --yes
```

### Visual Studio Code and GitHub Copilot

Add the server to `.vscode/mcp.json` in your workspace:

```json
{
  "servers": {
    "metalama": {
      "type": "stdio",
      "command": "dnx",
      "args": [ "Metalama.Mcp", "--yes" ]
    }
  }
}
```

### Visual Studio

Add the same configuration to `.mcp.json` in the directory of your solution, or to `%USERPROFILE%\.mcp.json` for every
solution:

```json
{
  "servers": {
    "metalama": {
      "type": "stdio",
      "command": "dnx",
      "args": [ "Metalama.Mcp", "--yes" ]
    }
  }
}
```

### Cursor

Add the server to `.cursor/mcp.json` in your project, or to `~/.cursor/mcp.json` for every project:

```json
{
  "mcpServers": {
    "metalama": {
      "command": "dnx",
      "args": [ "Metalama.Mcp", "--yes" ]
    }
  }
}
```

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
