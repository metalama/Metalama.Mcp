// Copyright (c) 2020-2025 SharpCrafters s.r.o. and contributors.
// SharpCrafters s.r.o. licenses this file to you under either the MIT license or a proprietary license, depending on the repository from which it was obtained.
// Refer to LICENSE.md in the repository root for complete details.

using PostSharp.Engineering.BuildTools;
using PostSharp.Engineering.BuildTools.BillOfMaterials;
using PostSharp.Engineering.BuildTools.Build;
using PostSharp.Engineering.BuildTools.Build.Model;
using PostSharp.Engineering.BuildTools.Build.Solutions;
using PostSharp.Engineering.BuildTools.Docker;
using MetalamaDependencies = PostSharp.Engineering.BuildTools.Dependencies.Definitions.MetalamaDependencies.V2027_0;

// The .NET 11 SDK, which global.json names as the main SDK of the product and which the build agent installs.
var dotNet11SdkVersion = MetalamaDependencies.Family.PreferredVersions.DotNetSdk.V_11_0;

// The .NET 10 SDK, which stays installed beside the .NET 11 one, because every project of this repository targets
// net10.0 and the .NET 11 SDK carries no .NET 10 runtime. The version comes from the product family, so that it
// matches the feature band that the Visual Studio version of the family installs.
var dotNet10SdkVersion = MetalamaDependencies.Family.PreferredVersions.DotNetSdk.V_10_0;

var product = new Product( MetalamaDependencies.MetalamaMcp )
{
    OverriddenBuildAgentRequirements = new ContainerRequirements( ContainerHostKind.Windows )
    {
        Components =
        [
            new DotNetComponent( dotNet11SdkVersion, DotNetComponentKind.Sdk ),
            new DotNetComponent( dotNet10SdkVersion, DotNetComponentKind.Sdk )
        ]
    },
    GenerateNuGetConfig = true,
    DotNetSdkVersion = new DotNetSdkVersion( dotNet11SdkVersion ),
    Solutions = [new DotNetSolution( "Metalama.Mcp.sln" ) { CanFormatCode = true }],
    PublicArtifacts = Pattern.Create( "Metalama.Mcp.$(PackageVersion).nupkg" ),

    // Bill of Materials
    ProjectUsages = [new ProjectUsageInfo( @"Metalama\.Mcp", DependentPackageUsageKind.Development )]
};

return new EngineeringApp( product ).Run( args );
