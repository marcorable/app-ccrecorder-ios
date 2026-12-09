
import UIKit
import Foundation

import ComposableArchitecture

@DependencyClient
struct AppInfoClient: Sendable {
    var settingsURL: @Sendable () -> URL? = { nil }
    var version: @Sendable () -> String? = { nil }
}

extension AppInfoClient {

    static let live: Self = .init(
        settingsURL: {
            URL(string: UIApplication.openSettingsURLString)
        },
        version: {
            Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
        }
    )

    static let preview: Self = .init(
        settingsURL: { nil },
        version: { "1.0" }
    )

}

extension DependencyValues {

    @DependencyEntry(
        liveValue: AppInfoClient.live,
        previewValue: AppInfoClient.preview
    )
    var appInfo: AppInfoClient = .init()

}
