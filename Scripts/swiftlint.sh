#!/bin/sh
# Xcode 빌드 단계에서 SwiftLint를 돌린다. 위반이 하나라도 있으면 빌드가 실패한다.
# 기준은 저장소 루트의 .swiftlint.yml (공통 기준은 .swiftlint.base.yml).

set -eu

cd "$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"

if command -v mise >/dev/null 2>&1; then
    mise_bin=mise
elif [ -x "$HOME/.local/bin/mise" ]; then
    mise_bin="$HOME/.local/bin/mise"
else
    echo "error: mise가 없어 SwiftLint를 실행할 수 없다. mise를 설치하고 'mise install'을 실행한다."
    exit 1
fi

if ! "$mise_bin" exec -- swiftlint version >/dev/null 2>&1; then
    echo "error: SwiftLint가 설치되지 않았다. 저장소 루트에서 'mise install'을 실행한다."
    exit 1
fi

"$mise_bin" exec -- swiftlint lint --strict --quiet
