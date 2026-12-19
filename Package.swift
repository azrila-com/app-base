// swift-tools-version: 6.2
import PackageDescription

#if !os(macOS) || !arch(arm64)
#error("AppBase requires a Mac with Apple silicon.")
#endif

let package = Package(
    name: "app-base",
    platforms: [.macOS(.v26)],
    products: [
        .library(name: "AppBase", targets: ["AppBase"]),
    ],
    targets: [
        .target(
            name: "AppBase",
            swiftSettings: [
                .defaultIsolation(MainActor.self),
                .enableUpcomingFeature("InferIsolatedConformances"),
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            ]
        ),
    ]
)
