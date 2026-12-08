// swift-tools-version:5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "Atlantis",
    platforms: [.macOS(.v10_15),
                .iOS(.v13),
                .tvOS(.v13),
                .watchOS(.v10),
                .visionOS(.v1)],
    products: [
        // Products define the executables and libraries produced by a package, and make them visible to other packages.
        .library(
            name: "Atlantis",
            targets: ["Atlantis"]),
    ],
    targets: [
        // Targets are the basic building blocks of a package. A target can define a module or a test suite.
        // Targets can depend on other targets in this package, and on products in packages which this package depends on.
        .target(
            name: "Atlantis",
            dependencies: [],
            path: "Sources",
            resources: [.copy("PrivacyInfo.xcprivacy")])
        ,
        // Objective-C callers for the tests, e.g. passing a block literal (a stack block)
        .target(
            name: "AtlantisTestSupport",
            path: "Tests/AtlantisTestSupport")
        ,
        .testTarget(
            name: "AtlantisTests",
            dependencies: ["Atlantis", "AtlantisTestSupport"],
            path: "Tests/atlantisTests",
            resources: [.process("Resources/sse-server.js")])
    ],
    swiftLanguageVersions: [.v5]
)
