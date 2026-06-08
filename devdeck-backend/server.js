const express = require('express')

const {exec} = require('child_process');
const Bonjour = require('bonjour-service');

const app = express();
const PORT = 3000;

// JSON 바디 파싱 미들웨어
app.use(express.json());

// 사용 이유: 원격 명령어 실행은 시스템 제어 권한을 다루기 때문에 매우 민감합니다. 
// 공유기 밖 외부망에서 악의적으로 접근하는 것을 원천 차단하기 위한 최소한의 필수 안전장치입니다.
// 1. 보안 미들웨어 : 로컬 네트워크(사설 IP) 요청만 허용
app.use((req, res, next) => {
    const clientIp = req.ip || req.connection.remoteAddress;

    // 로컬 루프백(127.x, ::1), 사설 IP 대역(192.168.x, 10.x, 172.x), 핫스팟(192.0.0.x) 및 IPv6(fe80::, 2001::) 대역 확인
    const isLocal = /^(::ffff:)?(127\.|192\.168\.|192\.0\.0\.|10\.|172\.(1[6-9]|2[0-9]|3[0-1])\.)|::1|^fe80:|^2001:/i.test(clientIp);
    
    if (!isLocal) {
        console.log(`❌ 외부 IP 차단됨: ${clientIp}`);
        return res.status(403).json({ status: 'error', message: 'Forbidden: Local network only' });
    }
    next(); // 검증 통과 시 다음 라우터로 이동
})

// 사용 이유: 앱 상단에 "서버와 연결됨(녹색불)" 같은 UI를 띄우기 위한 Ping 용도입니다.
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

// 사용 이유: Node.js 내장 모듈인 child_process.exec를 사용하면 터미널을 열고 키보드를 치는 것과 
// 동일한 효과를 냅니다. 맥OS에서는 open -a 명령어로 앱을 켤 수 있어 가장 직관적이고 강력한 방법입니다.
// 3. 앱/명령어 실행 API
app.post('/api/action/open', (req, res) => {
    const { actionType, appId, command } = req.body;

    console.log(`\n📥 [서버 수신] 아이폰에서 새로운 명령어가 도착했습니다!`);
    console.log(` - 요청 타입(actionType): ${actionType}`);
    console.log(` - 대상(appId/command): ${appId || command}`);

    let execCommand = '';

    if (actionType === 'app') {
        // macOS에서 앱 실행 명령어 (예: open -a "Visual Studio Code")
        execCommand = `open -a "${appId}"`;
    } else if (actionType === 'command') {
        // 커스텀 쉘 명령어 실행 (예: kill -9 3000)
        execCommand = command;
    } else {
        console.log(`❌ [서버] 잘못된 액션 타입입니다: ${actionType}`);
        return res.status(400).json({ status: 'error', message: 'Invalid actionType' });
    }

    console.log(`🚀 [서버 실행] 맥북 터미널에서 다음 명령어를 실행합니다: ${execCommand}`);

    // Node.js 프로세스 외부의 쉘(터미널)에 명령어 전달
    exec(execCommand, (error, stdout, stderr) => {
        if (error) {
            console.error(`🛑 [서버 에러] 실행 실패: ${error.message}`);
            return res.status(500).json({ status: 'error', message: 'Execution failed', detail: error.message });
        }
        console.log(`✅ [서버 완료] 명령어가 맥북에서 성공적으로 실행되었습니다!`);
        res.json({
            status: 'success',
            message: 'Action executed successfully',
            data: { actionType, appId, command }
        });
    });
});

app.listen(PORT, '::', () => {
    console.log(`\n[DevDeck] 서버가 실행 중입니다. (접속 대기 주소: http://[YOUR_MAC_HOSTNAME].local:${PORT})`);
});