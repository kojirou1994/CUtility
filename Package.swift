// swift-tools-version: 6.4

import PackageDescription
import CompilerPluginSupport

let package = Package(
  name: "CUtility",
  platforms: [.macOS(.v14), .iOS(.v15), .tvOS(.v15), .watchOS(.v9), .macCatalyst(.v15)],
  products: [
    .library(name: "SwiftExperimental", targets: ["SwiftExperimental"]),
    .library(name: "SwiftFix", targets: ["SwiftFix"]),
    .library(name: "CStringInterop", targets: ["CStringInterop"]),
    .library(name: "CUtility", targets: ["CUtility"]),
    .library(name: "CUtilityDarwin", targets: ["CUtilityDarwin"]),
    .library(name: "SyscallValue", targets: ["SyscallValue"]),
  ],
  dependencies: [
  ],
  targets: [
    .target(
      name: "SwiftExperimental",
      swiftSettings: [
        .strictMemorySafety(),
        .enableExperimentalFeature("BuiltinModule"),
        .enableExperimentalFeature("RawLayout"),
      ],
    ),
    .target(
      name: "SwiftFix",
      swiftSettings: [
        .strictMemorySafety(),
      ]
    ),
    .target(
      name: "CStringInterop",
      dependencies: ["SwiftFix"],
      swiftSettings: [
        .strictMemorySafety(),
        .enableExperimentalFeature("Lifetimes"),
      ],
    ),
    .target(
      name: "CUtility",
      dependencies: ["CStringInterop"],
      swiftSettings: [
        .strictMemorySafety(),
      ],
    ),
    .target(name: "CUtilityDarwin", dependencies: ["CUtility"]),
    .target(name: "CTestCode"),
    .testTarget(
      name: "CUtilityTests",
      dependencies: [
        "CUtility",
        "CTestCode",
        "SwiftExperimental",
      ]),
    .target(name: "SyscallValue", dependencies: ["CUtility"]),
    .testTarget(
      name: "SyscallValueTests",
      dependencies: ["SyscallValue"]),
  ]
)
