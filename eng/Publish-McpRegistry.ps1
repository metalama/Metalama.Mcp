# Publishes a released version of Metalama.Mcp to the official MCP Registry (registry.modelcontextprotocol.io).
#
# Run it after the NuGet package of the version is on nuget.org. The script takes the server.json from the package that
# nuget.org serves, so that the registry entry describes exactly what was released, waits until nuget.org serves the
# README, checks that the README carries the mcp-name marker, and publishes with mcp-publisher.
#
# Requirements:
#   - mcp-publisher on PATH, from https://github.com/modelcontextprotocol/registry/releases.
#   - Authentication to the io.github.metalama namespace. The registry grants it only to an Owner of the metalama GitHub
#     organization, and the interactive 'mcp-publisher login github' cannot prove that. Pass -GitHubToken (or set
#     MCP_REGISTRY_GITHUB_TOKEN) with a classic personal access token of an organization Owner that has the read:org
#     scope only. Without a token, the script assumes that 'mcp-publisher login' was already done.
#
# Example:
#   ./eng/Publish-McpRegistry.ps1 -Version 2027.0.13 -WhatIf

[CmdletBinding( SupportsShouldProcess )]
param(
    [Parameter( Mandatory )]
    [string] $Version,

    [string] $GitHubToken = $env:MCP_REGISTRY_GITHUB_TOKEN,

    [int] $TimeoutSeconds = 600
)

$ErrorActionPreference = 'Stop'

$packageId = 'metalama.mcp'
$serverName = 'io.github.metalama/metalama-mcp'
$lowerVersion = $Version.ToLowerInvariant()
$baseUrl = "https://api.nuget.org/v3-flatcontainer/$packageId/$lowerVersion"

# Wait until nuget.org serves the README: the registry reads it to verify the ownership of the package.
$elapsed = 0
while ( $true )
{
    try
    {
        $readme = ( Invoke-WebRequest -Uri "$baseUrl/readme" -ErrorAction Stop ).Content
        break
    }
    catch
    {
        if ( $elapsed -ge $TimeoutSeconds )
        {
            throw "nuget.org does not serve the README of Metalama.Mcp $Version after $elapsed seconds."
        }

        Write-Host "Waiting for nuget.org to serve Metalama.Mcp $Version ($elapsed s)."
        Start-Sleep -Seconds 15
        $elapsed += 15
    }
}

if ( $readme -notmatch "mcp-name: $( [regex]::Escape( $serverName ) )(\s|-->|<)" )
{
    throw "The README of Metalama.Mcp $Version has no 'mcp-name: $serverName' marker. The registry would reject it."
}

# Take server.json from the released package.
$workDirectory = Join-Path ( [System.IO.Path]::GetTempPath() ) "metalama-mcp-registry-$lowerVersion"
New-Item -ItemType Directory -Force -Path $workDirectory | Out-Null
$packagePath = Join-Path $workDirectory "$packageId.$lowerVersion.nupkg"
Invoke-WebRequest -Uri "$baseUrl/$packageId.$lowerVersion.nupkg" -OutFile $packagePath

Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [System.IO.Compression.ZipFile]::OpenRead( $packagePath )
try
{
    $entry = $zip.GetEntry( '.mcp/server.json' )

    if ( $null -eq $entry )
    {
        throw "Metalama.Mcp $Version contains no .mcp/server.json."
    }

    $serverJsonPath = Join-Path $workDirectory 'server.json'
    [System.IO.Compression.ZipFileExtensions]::ExtractToFile( $entry, $serverJsonPath, $true )
}
finally
{
    $zip.Dispose()
}

$serverJson = Get-Content $serverJsonPath -Raw | ConvertFrom-Json

if ( $serverJson.name -ne $serverName -or $serverJson.version -ne $Version -or $serverJson.packages[0].version -ne $Version )
{
    throw "The server.json of Metalama.Mcp $Version names '$( $serverJson.name )' $( $serverJson.version ), not '$serverName' $Version."
}

& mcp-publisher validate $serverJsonPath
if ( $LASTEXITCODE -ne 0 ) { throw "mcp-publisher validate failed." }

if ( $PSCmdlet.ShouldProcess( "$serverName $Version", 'Publish to the MCP Registry' ) )
{
    if ( $GitHubToken )
    {
        & mcp-publisher login github --token $GitHubToken
        if ( $LASTEXITCODE -ne 0 ) { throw "mcp-publisher login failed." }
    }

    & mcp-publisher publish $serverJsonPath
    if ( $LASTEXITCODE -ne 0 ) { throw "mcp-publisher publish failed." }

    Write-Host "Published: https://registry.modelcontextprotocol.io/v0.1/servers/$( [uri]::EscapeDataString( $serverName ) )/versions/$Version"
}
