# Status Trio DIY

[English](README.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · **한국어** · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (Brasil)](README.pt-BR.md) · [Русский](README.ru.md)

Status Trio DIY는 Status Trio를 기반으로 한 macOS 네이티브 상태 모니터입니다. `diy/tech-bold` 브랜치는 원형 레이아웃을 컴팩트한 상태 표시줄로 바꿉니다. 배터리, 연결, 음량 또는 하드웨어 측정값을 메뉴 막대나 Dock, 또는 두 곳 모두에 표시할 수 있습니다.

![밝은 모드, 어두운 모드, 배터리 부족 및 오프라인, 음소거 상태에서 비교한 세 가지 DIY 레이아웃](screenshots/status-trio-diy-layouts.png)

## 레이아웃과 측정값

**설정 → 앱 아이콘 → 전체 모양**에서 세 가지 레이아웃을 밝은 모드와 어두운 모드로 비교할 수 있습니다. 정상, 충전 중, 음소거, 배터리 부족 및 오프라인은 미리보기 상태이며 Mac의 실제 상태를 바꾸지 않습니다.

| 레이아웃 | 표시 방식 |
| --- | --- |
| **컴팩트 가로줄** | 배터리, 연결, 오른쪽 표시기를 테두리 없이 가로로 배치합니다. |
| **3칸 캡슐** | 하나의 캡슐을 가는 선으로 나누어 세 값을 표시합니다. |
| **연결 듀얼 캡슐** | 배터리를 한 캡슐에, 연결과 오른쪽 표시기를 다른 캡슐에 표시합니다. 확인할 수 있으면 Wi-Fi 주파수 대역 또는 LAN을 표시합니다. |

- **상단 아크:** Mac 배터리, AirPods 배터리 또는 하드웨어 측정값을 선택합니다. AirPods 측정값은 기기와 권한에 따라 달라지며, 읽을 수 없는 경우 대체 항목을 지정할 수 있습니다.
- **중앙 아이콘:** 네트워크, Bluetooth 기기, 현재 입력 소스, 배터리 백분율, 전력(W), 충전 상태를 선택할 수 있습니다.
- **하단 표시기:** 음량, Wi-Fi, 배터리, 사용자 지정 하드웨어 지표 또는 숨기기를 선택합니다. 네 개의 점, 가로 막대, 세로 막대를 지원합니다. 사용자 지정 항목은 추가 아이콘 없이 값, 단위와 눈금을 표시합니다. **측정값 글자 크기**는 85~120%로 조절할 수 있습니다.
- **모양:** 아이콘 크기와 눈금 두께를 조절할 수 있습니다. 충전 번개 애니메이션은 메뉴 막대와 Dock에서 각각 설정할 수 있습니다.

아이콘을 클릭하면 배터리 세부 정보와 전력 흐름, 네트워크, Bluetooth, 오디오, 밝기, 하드웨어 모니터링을 볼 수 있습니다. 이 버전에는 측정 가능한 경우의 메모리 압력 백분율, 최근 60초 동안의 앱별 에너지 사용량 순위(지원되는 경우 GPU 사용량 반영), 위치 권한 없이 로컬 IP를 표시하는 기능이 추가되었습니다. Wi-Fi 이름에는 여전히 위치 권한이 필요할 수 있습니다.

## 메인 아이콘 위치

설정 → 앱 아이콘 → 메인 아이콘 → 모양 → **메인 아이콘 위치** 에서 메뉴 막대에서 메인 아이콘이 있던 자리에 무엇을 표시할지 정합니다. 메인 아이콘(기본), 아무것도 표시하지 않음, 링 하나를 대신 표시하는 세 가지입니다.

- **가리기**: 자리 전체가 사라지며 클릭하거나 포커스할 빈 공간을 남기지 않습니다. 다른 링의 위치, 순서, 스위치는 그대로입니다.
- **링으로 교체**: 해당 링의 그림을 이 자리에 그립니다. 링 자체 항목은 남으므로 비활성화된 링도 대신 쓸 수 있습니다.
- 링이 삭제되거나 다시 텍스트로 바뀌면 메인 아이콘으로 돌아갑니다. '가리기'를 고른 경우에는 돌아가지 않습니다.

## 로컬 DIY 빌드 설치

검증한 로컬 패키지는 **Apple Silicon용 1.13.1(빌드 138)**입니다. `Status-Trio-DIY-1.13.1-138-arm64.dmg`를 열고 **Status Trio DIY.app**을 **응용 프로그램** 폴더로 드래그하세요. 번들 ID는 원본 앱과 다른 `local.statustrio.diy.status-strip`입니다.

- 로컬 ad-hoc 서명 패키지이며 Apple 공증을 받지 않았습니다. 이 서명에서는 권한이 필요한 도우미를 사용하는 전원 제어가 작동하지 않습니다.
- 원본의 자동 업데이트와 프로덕션용 텔레메트리는 꺼져 있습니다. 공식 Homebrew Cask와 릴리스는 DIY가 아닌 원본 앱을 설치합니다.
- 배포 대상은 macOS 13이며 바이너리에서 확인했습니다. Ventura에서의 실행은 아직 검증하지 않았습니다.
- 내려받기: [Gitee 릴리스](https://gitee.com/sidney_admin/status-trio-diy/releases) · [GitHub Releases](https://github.com/sunhaixin06/status-trio/releases)

## 빌드 및 검증

Swift 6 및 macOS 26 이상 SDK가 필요합니다. 휴대전화 배터리 도우미를 소스에서 처음 빌드하려면 `autoconf`, `automake`, `libtool`, `pkg-config`를 설치하세요. [도우미 빌드 안내](Support/MobileBatteryHelper/ThirdPartyNotices/NOTICE.md)를 참고하세요.

```bash
git clone --branch diy/tech-bold https://github.com/sunhaixin06/status-trio.git status-trio-diy
# Gitee mirror: git clone --branch diy/tech-bold https://gitee.com/sidney_admin/status-trio-diy.git status-trio-diy
cd status-trio-diy
bash scripts/verify-local.sh full
bash scripts/package-diy.sh 138 ./dist/diy
```

패키지 스크립트는 현재 Mac의 아키텍처에 맞게 빌드하며 앱을 실행, 설치 또는 배포하지 않습니다. 빌드 번호는 `Support/Info.plist`의 기준 번호보다 커야 합니다. 같은 이름의 DMG가 있으면 번호나 출력 경로를 바꾸세요. 문서만 변경한 경우 `bash scripts/verify-local.sh docs`를 실행하세요.

빌드 138은 원본 `main`(`8623e5ea8`)을 `diy/tech-bold`에 파일 단위로 결합해 브랜치를 교체하지 않고 DIY 상태 스트립을 유지합니다. 5304개 Swift 테스트, `verify-local.sh full`, Release 빌드, 번들 계약 및 DMG 읽기 전용 마운트를 통과했습니다. 실제 UI와 물리적 액세서리는 테스트하지 않았습니다.`scripts/release-gitee.sh` 는 패키징, 두 미러 푸시, Gitee 릴리스 게시를 한 번에 하며 토큰은 `GITEE_TOKEN` 환경 변수에서 읽습니다.

## 원본 프로젝트와 라이선스

원본 Status Trio는 [lingyired](https://github.com/lingyired)가 만들었습니다. 공식 릴리스와 이전 스크린샷은 [원본 프로젝트](https://github.com/lingyired/status-trio)의 자료입니다.

Copyright 2026 lingyired. [Apache-2.0](LICENSE) 라이선스를 따릅니다. [NOTICE](NOTICE)와 [서드파티 라이선스](docs/legal/third-party-licenses.md)를 참고하세요.
