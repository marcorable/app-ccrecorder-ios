
import Testing
import Foundation

import ComposableArchitecture

@testable import Presentation

@Suite("설정 화면 Feature")
@MainActor
struct SettingScreenFeatureTests {
    @Test("튜토리얼 다시보기를 누르면 온보딩을 띄운다")
    func presentTutorial() async {
        let store = TestStore(
            initialState: SettingScreen.Root.Feature.State(),
            reducer: { SettingScreen.Root.Feature() }
        )

        await store.send(.view(.tutorialButtonTapped)) {
            $0.tutorial = .init()
        }
    }

    @Test("화면이 나타나면 앱 버전을 표시한다")
    func appVersionShown() async {
        let store = TestStore(
            initialState: SettingScreen.Root.Feature.State(),
            reducer: { SettingScreen.Root.Feature() },
            withDependencies: {
                $0.appInfo.version = { "1.2.3" }
            }
        )

        await store.send(.view(.appeared)) {
            $0.appVersion = "1.2.3"
        }
    }

    @Test("앱 버전을 알 수 없으면 알 수 없음으로 표시한다")
    func appVersionMissing() async {
        let store = TestStore(
            initialState: SettingScreen.Root.Feature.State(),
            reducer: { SettingScreen.Root.Feature() },
            withDependencies: {
                $0.appInfo.version = { nil }
            }
        )

        await store.send(.view(.appeared)) {
            $0.appVersion = "알 수 없음"
        }
    }

}
