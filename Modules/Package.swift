// swift-tools-version: 6.2
//
// All feature and library modules live in this one local Swift package.
//
//   Library modules   -> Cache, CacheTest, DesignSystem
//   Component modules -> RunComponent, ProgressComponent, SettingsComponent, RewardsComponent  (domain + data, no UI framework)
//   UI modules        -> HomeUI, RunUI, ResultsUI, SettingsUI, AchievementsUI, ShopUI  (presentation: ViewModels + SwiftUI views)
//   App module        -> the Xcode app target (composition root + navigation), see ../project.yml
//
// SwiftPM enforces the dependency rules: a target can only `import` what is
// listed in its `dependencies`.

import PackageDescription

/// UI modules default to MainActor isolation (Swift 6.2). Component and
/// library modules stay nonisolated so they can be used from any context.
let uiSwiftSettings: [SwiftSetting] = [
    .defaultIsolation(MainActor.self),
]

let package = Package(
    name: "Modules",
    defaultLocalization: "en",
    platforms: [.iOS(.v26)],
    products: [
        .library(name: "Cache", targets: ["Cache"]),
        .library(name: "DesignSystem", targets: ["DesignSystem"]),
        .library(name: "RunComponent", targets: ["RunComponent"]),
        .library(name: "ProgressComponent", targets: ["ProgressComponent"]),
        .library(name: "SettingsComponent", targets: ["SettingsComponent"]),
        .library(name: "RewardsComponent", targets: ["RewardsComponent"]),
        .library(name: "HomeUI", targets: ["HomeUI"]),
        .library(name: "RunUI", targets: ["RunUI"]),
        .library(name: "ResultsUI", targets: ["ResultsUI"]),
        .library(name: "SettingsUI", targets: ["SettingsUI"]),
        .library(name: "AchievementsUI", targets: ["AchievementsUI"]),
        .library(name: "ShopUI", targets: ["ShopUI"]),
    ],
    targets: [
        // MARK: Library modules

        .target(name: "Cache"),
        .target(name: "CacheTest", dependencies: ["Cache"]),
        .testTarget(name: "CacheTests", dependencies: ["Cache"]),

        // Every colour, font, spacing value, icon, 3D scene and styled control
        // comes from here. scripts/check-design-system.sh fails if a UI module
        // styles anything itself.
        .target(
            name: "DesignSystem",
            resources: [.process("Resources")],
            swiftSettings: uiSwiftSettings
        ),
        .testTarget(name: "DesignSystemTests", dependencies: ["DesignSystem"], swiftSettings: uiSwiftSettings),

        // MARK: Component modules

        // The courses and the rules of a run: speed, boosts, slow-downs, tap
        // timing and finish time. Pure values in, pure values out.
        .target(name: "RunComponent"),
        .testTarget(name: "RunComponentTests", dependencies: ["RunComponent"]),

        // Best times and stars per course, saved on the device.
        .target(name: "ProgressComponent", dependencies: ["Cache"]),
        .testTarget(name: "ProgressComponentTests", dependencies: ["ProgressComponent", "CacheTest"]),

        // What the player has chosen in Settings, saved on the device.
        .target(name: "SettingsComponent", dependencies: ["Cache"]),
        .testTarget(name: "SettingsComponentTests", dependencies: ["SettingsComponent", "CacheTest"]),

        // Bones, achievements and what Biscuit wears, saved on the device.
        .target(name: "RewardsComponent", dependencies: ["Cache"]),
        .testTarget(name: "RewardsComponentTests", dependencies: ["RewardsComponent", "CacheTest"]),

        // MARK: UI modules

        // Home and the course list.
        .target(
            name: "HomeUI",
            dependencies: ["RunComponent", "ProgressComponent", "DesignSystem"],
            resources: [.process("Resources")],
            swiftSettings: uiSwiftSettings
        ),
        .testTarget(name: "HomeUITests", dependencies: ["HomeUI", "RunComponent", "ProgressComponent", "CacheTest"], swiftSettings: uiSwiftSettings),

        // Pre-run countdown, the run itself and the pause card.
        .target(
            name: "RunUI",
            dependencies: ["RunComponent", "ProgressComponent", "DesignSystem"],
            resources: [.process("Resources")],
            swiftSettings: uiSwiftSettings
        ),
        .testTarget(name: "RunUITests", dependencies: ["RunUI", "RunComponent", "ProgressComponent", "CacheTest"], swiftSettings: uiSwiftSettings),

        // The results screen after a finished run.
        .target(
            name: "ResultsUI",
            dependencies: ["RunComponent", "ProgressComponent", "RewardsComponent", "DesignSystem"],
            resources: [.process("Resources")],
            swiftSettings: uiSwiftSettings
        ),
        // Settings and Timing assist.
        .target(
            name: "SettingsUI",
            dependencies: ["SettingsComponent", "DesignSystem"],
            resources: [.process("Resources")],
            swiftSettings: uiSwiftSettings
        ),
        .testTarget(name: "SettingsUITests", dependencies: ["SettingsUI", "SettingsComponent", "CacheTest"], swiftSettings: uiSwiftSettings),

        // The achievement cards.
        .target(
            name: "AchievementsUI",
            dependencies: ["RewardsComponent", "DesignSystem"],
            resources: [.process("Resources")],
            swiftSettings: uiSwiftSettings
        ),
        .testTarget(name: "AchievementsUITests", dependencies: ["AchievementsUI", "RewardsComponent", "CacheTest"], swiftSettings: uiSwiftSettings),

        // Dress Biscuit with bones.
        .target(
            name: "ShopUI",
            dependencies: ["RewardsComponent", "DesignSystem"],
            resources: [.process("Resources")],
            swiftSettings: uiSwiftSettings
        ),
        .testTarget(name: "ShopUITests", dependencies: ["ShopUI", "RewardsComponent", "CacheTest"], swiftSettings: uiSwiftSettings),

        .testTarget(name: "ResultsUITests", dependencies: ["ResultsUI", "RunComponent", "ProgressComponent", "RewardsComponent", "CacheTest"], swiftSettings: uiSwiftSettings),
    ]
)
