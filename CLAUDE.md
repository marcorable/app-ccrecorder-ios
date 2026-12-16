# CCRecorder

영어 회화를 녹음해 다시 들으며 모르는 단어와 문장을 기록하는 iOS 앱이다.

## 빌드와 테스트

`CCRecorder.xcworkspace`와 `project.xcproj`는 Git에서 제외된 생성물이다. 새 워크트리에서는 먼저 생성한다. 명령은 저장소 루트에서 실행한다. 밖에서는 `mise -C <저장소 경로> exec -- …`를 써야 `.mise.toml`의 고정 버전이 잡힌다.

```sh
# 프로젝트 생성 (워크트리를 새로 만들었거나 Project.swift를 고친 뒤)
mise exec -- tuist generate --no-open

# 빌드
xcodebuild build \
  -workspace CCRecorder.xcworkspace \
  -scheme App \
  -configuration Debug \
  -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO

# 유닛 테스트
xcodebuild test \
  -workspace CCRecorder.xcworkspace \
  -scheme App \
  -testPlan CI-Unit \
  -destination 'platform=iOS Simulator,name=iPhone 15 Pro,OS=18.0'
```

- UI 테스트는 `-testPlan Local-UI`로 실행한다. 실행 시간이 길어 화면 흐름을 바꿨을 때만 돌린다.
- 시뮬레이터 이름과 OS가 없으면 `xcrun simctl list devices available`로 확인해 바꾼다.
- CI와 같은 조건으로 재현할 때는 `.github/workflows/ci.yml`의 명령을 쓴다.
- 건너뛴 테스트는 통과로 적지 않는다.
- CI는 PR에서만 돈다. `develop` 대상 PR은 GitHub Actions(`.github/workflows/ci.yml`)의 `Build and Test` 체크가 통과해야 merge된다. 빌드와 `CI-Unit` 테스트를 돌리고, lint는 빌드 단계에서 함께 돈다.
- CD는 `release`로 merge될 때 Xcode Cloud가 돌린다.
- 그래서 `develop`에 merge된 커밋에는 GitHub 체크가 없다. `develop` 대상 PR은 merge 뒤에 기다릴 CI·CD가 없으며, PR의 `Build and Test` 통과로 CI 확인을 마친다. Developer 이슈는 merge를 확인하면 바로 마무리한다.

## 놓치기 쉬운 것

- `DataFactory`의 Repository(`recordFileRepository` 제외)와 `DomainFactory`의 Usecase는 `weak static`으로 공유한다. 기존 인스턴스가 살아 있으면 새로 넘긴 인자는 무시된다.
- 의존성 수와 생성된 라이선스 수가 다르면 빌드가 실패한다. 의존성을 바꾸면 빌드로 갱신된 `Settings.bundle`도 함께 커밋한다.
- 새 테스트 타깃은 `Project.swift`뿐 아니라 `Project/App/Tests/Plans/`의 `App`과 `CI-Unit` 플랜에도 등록한다. 빠지면 CI에서 돌지 않는다.
- 기획 문서(PRD, 기능명세서)는 `docs/product/`에 있다.

## 코드 스타일

- 기준 Feature: `Project/App/Presentation/Sources/UserInterface/Sheet/RecordScreen/` (테스트: `Project/App/Presentation/Tests/Unit/RecordScreen.*Tests.swift`)
- 기준은 SwiftFormat(`.swiftformat`)과 SwiftLint(`.swiftlint.yml`)가 강제한다. `.swift`를 고치면 훅이 바로 포맷하고 위반을 알려 준다. 빌드에서도 위반은 에러다.
- `.swiftlint.base.yml`, `.swiftformat`, `.editorconfig`는 marcorable-squad `fields/ios/lint/`의 사본이고 `.claude/settings.json`은 `fields/claude-settings.json`의 사본이다. 기준을 바꾸려면 squad에서 고치고 `sync.sh`로 복사한다.
- 도구는 `mise install`로 설치한다. 직접 돌릴 때:

```sh
mise exec -- swiftformat Project/App
mise exec -- swiftlint lint --strict
```
