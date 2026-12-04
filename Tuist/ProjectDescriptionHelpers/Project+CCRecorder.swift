
import ProjectDescription

public enum CCRecorderProject {
    public static let organizationName = "pseapplications"
    public static let destinations = Destinations.iOS
    public static let deploymentTargets = DeploymentTargets.iOS("18.0")
}

public extension Settings {

    static var ccRecorder: Self {
        .settings(base: ccRecorderBase)
    }

    static var ccRecorderPresentation: Self {
        .settings(
            base: ccRecorderBase.merging(
                ["STRING_CATALOG_GENERATE_SYMBOLS": "YES"],
                uniquingKeysWith: { _, new in new }
            )
        )
    }

}

private extension Settings {

    static var ccRecorderBase: SettingsDictionary {
        [
            "ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS": "YES",
            "DEVELOPMENT_TEAM": "9486RJPBM5",
            "LOCALIZATION_PREFERS_STRING_CATALOGS": "YES",
            "SWIFT_EMIT_LOC_STRINGS": "YES",
            "SWIFT_VERSION": "6.0",
        ]
    }

}

public extension Target {

    static func module(
        name: String,
        product: Product = .framework,
        buildableFolders: [BuildableFolder],
        resources: ResourceFileElements? = nil,
        dependencies: [TargetDependency] = [],
        settings: Settings = .ccRecorder
    ) -> Self {
        .target(
            name: name,
            destinations: CCRecorderProject.destinations,
            product: product,
            bundleId: "com.\(CCRecorderProject.organizationName).\(name)",
            deploymentTargets: CCRecorderProject.deploymentTargets,
            infoPlist: .default,
            resources: resources,
            buildableFolders: buildableFolders,
            dependencies: dependencies,
            settings: settings
        )
    }

    static func tests(
        name: String,
        buildableFolders: [BuildableFolder],
        dependencies: [TargetDependency]
    ) -> Self {
        .target(
            name: name,
            destinations: CCRecorderProject.destinations,
            product: .unitTests,
            bundleId: "com.\(CCRecorderProject.organizationName).\(name)",
            deploymentTargets: CCRecorderProject.deploymentTargets,
            infoPlist: .default,
            buildableFolders: buildableFolders,
            dependencies: dependencies,
            settings: .ccRecorder
        )
    }

}
