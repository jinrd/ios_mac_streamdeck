# 📱 Mac-iOS StreamDeck (Direct IPv6 Hotspot Mode)

아이폰을 스트림덱처럼 활용하여 맥북의 앱을 실행하거나 시스템 명령(화면 끄기 등)을 원격으로 실행하는 프로젝트입니다. 터널링 서버의 503 에러를 극복하기 위해 **핫스팟 직접 연결(IPv6 호환)** 방식을 사용합니다.

## 🌟 주요 기능
* **초고속 반응**: 무료 클라우드 터널링(localtunnel 등)을 거치지 않고 아이폰 핫스팟의 로컬망을 직접 타기 때문에 누르는 즉시(0.001초) 맥북이 반응합니다.
* **실시간 연결 상태 (Polling)**: 앱이 켜져 있는 동안 2초마다 백그라운드에서 핑(Ping)을 보내 맥북과의 연결 상태를 실시간으로 화면(Online/Offline)에 표시합니다.
* **커스텀 매크로 지원**: `ContentView.swift`를 수정하여 내가 원하는 앱 실행이나 터미널 명령어(예: `pmset displaysleepnow`)를 마음대로 맵핑할 수 있습니다.

---

## 🛠 실행 방법 및 주의사항

### 1. 백엔드 서버 (Node.js) 설정
1. 맥북 터미널에서 `devdeck-backend` 폴더로 이동하여 `npm install`을 실행해 필수 모듈을 설치합니다.
2. 터미널에서 `./start.sh` 스크립트를 실행하여 서버를 가동합니다.
   * `start.sh`를 실행하면 포트 3000번에서 IPv4/IPv6 공용( `::` )으로 수신 대기를 시작합니다.

### 2. iOS 앱 설정 (필수 수정 사항!)
이 프로젝트는 아이폰과 맥북이 동일한 핫스팟 네트워크망에 묶여 있을 때, 맥북의 **고유 호스트 네임(.local)**을 통해 기기를 찾아냅니다. 따라서 다운로드 후 앱 코드를 본인의 맥북 이름으로 변경해야 합니다.

1. 맥북 터미널을 열고 `scutil --get LocalHostName` 을 입력하여 본인 맥북의 영문 호스트 네임을 확인합니다. (예: `ji`)
2. Xcode에서 `StreamDeck/NetworkManager.swift` 파일을 엽니다.
3. 17번째 줄 부근의 `serverURL` 변수를 찾아 아래와 같이 본인의 맥북 이름으로 수정합니다.
   ```swift
   // 예시: 맥북 이름이 'ji' 인 경우
   @Published var serverURL: String = "http://ji.local:3000"
   ```
4. 아이폰을 맥북에 USB로 연결하거나 같은 와이파이(또는 핫스팟)에 연결한 뒤 앱을 빌드(Cmd+R)합니다.

### 3. 필수 권한 알림 (Local Network)
최초 실행 시 아이폰 화면에 **"로컬 네트워크 권한을 허용하겠습니까?"** 라는 팝업이 뜹니다. 
기기 간 다이렉트 통신을 위해 반드시 **허용**을 눌러주셔야 합니다. (거부 시 영원히 Offline 상태가 됩니다.)

---

## ⚠️ Trouble Shooting (에러 해결)

* **계속 Offline(빨간불)이 뜨는 경우**
  * 맥북의 Node.js 서버(`start.sh`)가 정상적으로 켜져 있는지 확인하세요.
  * 아이폰 설정 > StreamDeck 앱에서 '로컬 네트워크' 권한이 켜져 있는지 확인하세요.
  * 맥북과 아이폰이 핫스팟이나 동일한 와이파이에 연결되어 있는지 확인하세요.
  * `NetworkManager.swift`에 적은 호스트 네임(`.local`)이 실제 맥북의 이름과 일치하는지 확인하세요.

---
*Created as a personal private project. Open for extension and customization.*
