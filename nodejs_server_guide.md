# Node.js 백엔드 서버 구현 가이드 (DevDeck)

직접 코드를 작성하실 수 있도록 **구현 순서**와 **필요한 코드**, 그리고 **동작 원리 및 사용 이유**를 단계별로 안내해 드립니다.

## 1. 프로젝트 초기화 및 패키지 설치

터미널을 열고 백엔드 서버를 구성할 폴더를 만든 후, 프로젝트를 초기화합니다.

```bash
mkdir devdeck-backend
cd devdeck-backend
npm init -y
npm install express bonjour-service
```

> [!TIP]
> **이유 및 동작 원리**:
> - `express`: 빠르고 가벼운 웹 서버를 구축하기 위해 사용하는 프레임워크입니다.
> - `bonjour-service`: iOS 기기가 서버의 IP를 몰라도 도메인(`devdeck.local`)을 통해 서버를 자동으로 찾을 수 있도록 mDNS(Bonjour) 브로드캐스팅을 지원하는 라이브러리입니다. (기존 `bonjour` 패키지는 업데이트가 멈춰있어 최신 환경에 적합한 `bonjour-service`를 사용합니다.)

---

## 2. 기본 서버 및 라우팅 설정 (`server.js`)

프로젝트 루트에 `server.js` 파일을 생성하고 아래 코드를 차례대로 작성합니다.

```javascript
const express = require('express');
const { exec } = require('child_process');
const Bonjour = require('bonjour-service');

const app = express();
const PORT = 3000;

// JSON 바디 파싱 미들웨어
app.use(express.json());
```

### 2.1. 보안 미들웨어 (내부망 검증)

원격 제어 앱이기 때문에, 같은 와이파이 네트워크에 있는 기기의 요청만 수락하도록 보안 장치를 둡니다.

```javascript
// 1. 보안 미들웨어: 로컬 네트워크(사설 IP) 요청만 허용
app.use((req, res, next) => {
    const clientIp = req.ip || req.connection.remoteAddress;
    
    // 로컬 루프백(127.x, ::1) 및 사설 IP 대역(192.168.x, 10.x, 172.16~31.x)을 확인하는 정규식
    const isLocal = /^(::ffff:)?(127\.|192\.168\.|10\.|172\.(1[6-9]|2[0-9]|3[0-1])\.)|::1/.test(clientIp);
    
    if (!isLocal) {
        return res.status(403).json({ status: 'error', message: 'Forbidden: Local network only' });
    }
    next(); // 검증 통과 시 다음 라우터로 이동
});
```
> **사용 이유**: 원격 명령어 실행은 시스템 제어 권한을 다루기 때문에 매우 민감합니다. 공유기 밖 외부망에서 악의적으로 접근하는 것을 원천 차단하기 위한 최소한의 필수 안전장치입니다.


### 2.2. 상태 체크 API (`Status`)

iOS 앱이 처음 실행될 때 서버가 살아있는지 체크하는 용도의 API입니다.

```javascript
// 2. 상태 체크 API
app.get('/api/action/status', (req, res) => {
    res.json({
        status: 'success',
        data: {
            server: 'online',
            os: process.platform,
            hostname: require('os').hostname(),
            uptime: process.uptime()
        }
    });
});
```
> **사용 이유**: 앱 상단에 "서버와 연결됨(녹색불)" 같은 UI를 띄우기 위한 Ping 용도입니다.

### 2.3. 명령어/앱 실행 API (`Open`)

iOS 기기에서 버튼을 눌렀을 때 맥북에서 실제 명령을 수행하는 핵심 API입니다.

```javascript
// 3. 앱/명령어 실행 API
app.post('/api/action/open', (req, res) => {
    const { actionType, appId, command } = req.body;

    let execCommand = '';

    if (actionType === 'app') {
        // macOS에서 앱 실행 명령어 (예: open -a "Visual Studio Code")
        execCommand = `open -a "${appId}"`;
    } else if (actionType === 'command') {
        // 커스텀 쉘 명령어 실행 (예: kill -9 3000)
        execCommand = command;
    } else {
        return res.status(400).json({ status: 'error', message: 'Invalid actionType' });
    }

    // Node.js 프로세스 외부의 쉘(터미널)에 명령어 전달
    exec(execCommand, (error, stdout, stderr) => {
        if (error) {
            console.error(`실행 오류: ${error.message}`);
            return res.status(500).json({ status: 'error', message: 'Execution failed', detail: error.message });
        }
        res.json({
            status: 'success',
            message: 'Action executed successfully',
            data: { actionType, appId, command }
        });
    });
});
```
> **사용 이유**: Node.js 내장 모듈인 `child_process.exec`를 사용하면 터미널을 열고 키보드를 치는 것과 동일한 효과를 냅니다. 맥OS에서는 `open -a` 명령어로 앱을 켤 수 있어 가장 직관적이고 강력한 방법입니다.

### 2.4. 서버 실행 및 Bonjour 서비스 브로드캐스팅

서버를 지정된 포트로 열고 로컬망 전체에 "나 여깄어!"라고 알리는 부분입니다.

```javascript
// 4. 서버 실행 및 Bonjour 서비스 등록
app.listen(PORT, () => {
    console.log(`[DevDeck] 서버가 http://localhost:${PORT} 에서 실행 중입니다.`);

    // Bonjour 브로드캐스팅 시작
    const instance = new Bonjour();
    instance.publish({ name: 'devdeck', type: 'http', port: PORT });
    
    console.log('[DevDeck] Bonjour 서비스 브로드캐스팅 시작 (devdeck.local)');
});
```
> **동작 원리 및 사용 이유**: `instance.publish`를 통해 현재 구동 중인 포트와 서비스 이름을 로컬망에 멀티캐스트로 쏩니다. 이렇게 하면 아이폰 쪽에서 백엔드의 IP(예: 192.168.0.10)가 바뀌더라도 `devdeck.local`이나 `_http._tcp` 타입으로 검색해서 알아서 찾아오게 됩니다.

---

## 3. 서버 실행 및 로컬 테스트

모든 코드를 작성했다면 터미널에서 아래 명령어로 서버를 켭니다.

```bash
node server.js
```

**동작 확인 방법:**
다른 터미널 창을 열어 본인의 맥북 안에서 직접 API를 테스트해 봅니다.

```bash
# 상태 체크 테스트
curl http://localhost:3000/api/action/status

# 앱 실행 테스트 (예: 계산기 띄우기)
curl -X POST http://localhost:3000/api/action/open \
-H "Content-Type: application/json" \
-d '{"actionType": "app", "appId": "Calculator"}'
```

계산기 앱이 정상적으로 열린다면 백엔드가 완벽하게 동작하는 것입니다! 코드를 작성하시다가 막히는 부분이나 에러가 발생하면 언제든지 말씀해 주세요.
