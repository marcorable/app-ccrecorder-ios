<!-- marcorable-kit:common:marcorable-tca:start -->
# Marcorable 공통 에이전트 문서 — marcorable-tca

- 공통 정본은 `agent-common/`이다. `.claude/`, `.agents/`의 문서는 생성물이므로 직접 수정하지 않는다.
- 코드 작업 전에는 관련 `agent-common/marcorable-tca/rules/` 문서를 읽고 따른다.
- 절차 작업 전에는 해당 스킬을 사용한다. 스킬의 실제 내용은 `agent-common/marcorable-tca/skills/`에 있다.
<!-- marcorable-kit:common:marcorable-tca:end -->

<!-- marcorable-kit:common:marcorable-swiftui:start -->
# Marcorable 공통 에이전트 문서 — marcorable-swiftui

- 공통 정본은 `agent-common/`이다. `.claude/`, `.agents/`의 문서는 생성물이므로 직접 수정하지 않는다.
- 코드 작업 전에는 관련 `agent-common/marcorable-swiftui/rules/` 문서를 읽고 따른다.
- 절차 작업 전에는 해당 스킬을 사용한다. 스킬의 실제 내용은 `agent-common/marcorable-swiftui/skills/`에 있다.
<!-- marcorable-kit:common:marcorable-swiftui:end -->

<!-- marcorable-kit:common:marcorable-github:start -->
# Marcorable 공통 에이전트 문서 — marcorable-github

- 공통 정본은 `agent-common/`이다. `.claude/`, `.agents/`의 문서는 생성물이므로 직접 수정하지 않는다.
- 절차 작업 전에는 해당 스킬을 사용한다. 스킬의 실제 내용은 `agent-common/marcorable-github/skills/`에 있다.
<!-- marcorable-kit:common:marcorable-github:end -->

<!-- marcorable-kit:common:marcorable-swift:start -->
# Marcorable 공통 에이전트 문서 — marcorable-swift

- 공통 정본은 `agent-common/`이다. `.claude/`, `.agents/`의 문서는 생성물이므로 직접 수정하지 않는다.
- 코드 작업 전에는 관련 `agent-common/marcorable-swift/rules/` 문서를 읽고 따른다.
- 절차 작업 전에는 해당 스킬을 사용한다. 스킬의 실제 내용은 `agent-common/marcorable-swift/skills/`에 있다.
<!-- marcorable-kit:common:marcorable-swift:end -->

<!-- marcorable-kit:common:marcorable-ui:start -->
# Marcorable 공통 에이전트 문서 — marcorable-ui

- 공통 정본은 `agent-common/`이다. `.claude/`, `.agents/`의 문서는 생성물이므로 직접 수정하지 않는다.
- 절차 작업 전에는 해당 스킬을 사용한다. 스킬의 실제 내용은 `agent-common/marcorable-ui/skills/`에 있다.
<!-- marcorable-kit:common:marcorable-ui:end -->

<!-- marcorable-kit:common:marcorable-application:start -->
# Marcorable 공통 에이전트 문서 — marcorable-application

- 공통 정본은 `agent-common/`이다. `.claude/`, `.agents/`의 문서는 생성물이므로 직접 수정하지 않는다.
- 코드 작업 전에는 관련 `agent-common/marcorable-application/rules/` 문서를 읽고 따른다.
- 절차 작업 전에는 해당 스킬을 사용한다. 스킬의 실제 내용은 `agent-common/marcorable-application/skills/`에 있다.
<!-- marcorable-kit:common:marcorable-application:end -->

# CCRecorder

영어 회화를 녹음해 다시 들으며 모르는 단어와 문장을 기록하는 iOS 앱이다.

## 빌드와 테스트

`CCRecorder.xcworkspace`와 `project.xcproj`는 Git에서 제외된 생성물이다. 새 워크트리에서는 먼저 생성한다.

```sh
# 프로젝트 생성 (워크트리를 새로 만들었거나 Project.swift를 고친 뒤)
tuist generate --no-open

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
- 실제 마이크가 필요한 `AudioRecorderTests`는 권한이 없으면 건너뛴다. 건너뛴 테스트는 통과로 적지 않는다.
