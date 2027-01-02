// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ietf-rfc-6838",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "IETF RFC 6838", targets: ["IETF RFC 6838"])
    ],
    traits: [
        .trait(name: "Coder", description: "Media types as coder's Textual, which states their text for every format")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/coder", branch: "main"),
        .package(url: "https://github.com/rule-codes/ascii", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
    ],
    targets: [
        .target(
            name: "IETF RFC 6838",
            dependencies: [
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Coder"])),
                .product(name: "ASCII", package: "ascii"),
                .product(name: "IETF RFC", package: "ietf-rfc"),
            ]
        ),
        .testTarget(
            name: "IETF RFC 6838 Tests",
            dependencies: [.target(name: "IETF RFC 6838"), .product(name: "Coder", package: "coder", condition: .when(traits: ["Coder"]))]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
