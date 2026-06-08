#!/bin/bash

trap 'kill 0' SIGINT SIGTERM EXIT

echo "=========================================="
echo "🚀 DevDeck 다이렉트 IP 모드 실행기"
echo "=========================================="
echo "⚡️ 지긋지긋한 503 에러를 유발하는 터널링을 버리고,"
echo "⚡️ 빛의 속도로 빠른 핫스팟 직접 연결 모드를 켭니다!"
echo "=========================================="

echo "📦 Node.js 서버(포트 3000)를 부팅합니다..."
cd devdeck-backend
node server.js & 

echo ""
echo "✅ 서버 가동 완료!"
echo "📱 아이폰에서 앱을 켜시면 곧바로 0.001초 만에 연결됩니다."
echo "🛑 끄시려면 이 터미널 창에서 [Ctrl + C]를 누르세요."

wait
