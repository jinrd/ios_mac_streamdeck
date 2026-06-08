import Foundation
import Network // iOS에서 와이파이나 로컬 네트워크 기기를 핑(Ping)/탐색할 때 쓰는 도구
import Combine // 내 변수 상태가 바뀌면 뷰(화면)에 "새로고침 해!" 라고 실시간으로 방송(알려주기)하기 위해 쓰는 반응형 도구

// MARK: - 네트워크 통신 매니저
// class: 구조체(struct)와 비슷하지만, 복사본이 생기지 않고 하나의 원본을 뷰들이 '공유'해서 쓸 수 있게 해주는 객체 생성 키워드입니다.
// : ObservableObject: "나는 값이 변하면 밖으로 방송(Observe)할 수 있는 특별한 객체다!" 라는 뜻의 약속(프로토콜)입니다.
class NetworkManager: ObservableObject {
    
    // @Published: 이 라벨이 붙은 변수는 값이 변경될 때마다 뷰(ContentView)에 "나 값 바뀌었어 다시 그려!" 하고 알림을 쏴줍니다.
    // var: 값이 언제든 변할 수 있는 변수(상자)입니다.
    // Bool: 참(true) 또는 거짓(false) 둘 중 하나만 들어가는 스위치 같은 타입입니다.
    // = false: 처음 앱을 켰을 때는 무조건 연결 안 됨(false) 상태로 시작하라는 뜻입니다.
    @Published var isConnected: Bool = false
    
    // String: 문자열(글자)    // 🔥 핫스팟의 복잡한 IPv6 환경을 뚫고 들어가기 위해, 맥북의 고유 이름(.local)으로 바로 접속합니다.
    // ⚠️ 깃허브 업로드용으로 숨김 처리했습니다. 다운로드 후 자신의 맥북 이름(예: ji)으로 변경하세요!
    @Published var serverURL: String = "http://[YOUR_MAC_HOSTNAME].local:3000"
    
    // private: "나(NetworkManager) 혼자만 쓸 변수니까 외부에서 접근 금지!" 라는 보안 잠금쇠입니다.
    // var browser: NWBrowser? -> NWBrowser는 허공에서 기기를 찾는 애플 기본 도구입니다. 
    // 뒤에 붙은 물음표(?)는 "이 상자는 비어있을 수도 있다(nil)"라는 뜻의 '옵셔널' 기호입니다.
    private var browser: NWBrowser?
    
    // 주기적으로 핑을 보내기 위한 타이머 보관함입니다.
    private var cancellables = Set<AnyCancellable>()
    
    // init(): Initialization의 약자로, 이 클래스가 세상에 처음 태어날 때(객체가 생성될 때) 자동으로 딱 1번 실행되는 초기화 함수입니다.
    init() {
        checkServerStatus() // 태어나자마자 서버 생존 여부 체크를 시작합니다.
        
        // Timer.publish: 2초마다 심장 박동(Ping)처럼 알람을 울려주는 타이머입니다.
        // 서버가 껐다 켜져도 아이폰이 2초마다 계속 확인하므로 자동으로 재연결(Online) 됩니다.
        Timer.publish(every: 2.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in // [weak self]로 좀비 메모리(메모리 누수)를 방지합니다.
                self?.checkServerStatus()
            }
            .store(in: &cancellables)
    }
    
    // MARK: - 1. 자동 탐색 함수 (현재 미사용)
    /*
    private func startBrowsing() {
        let parameters = NWParameters()
        parameters.includePeerToPeer = true // 와이파이뿐만 아니라 기기 간 직접 연결(P2P)도 허용해라.
        
        // NWBrowser: 허공에 떠도는 네트워크 신호를 라디오처럼 스캔하는 기계입니다.
        browser = NWBrowser(for: .bonjour(type: "_http._tcp", domain: "local."), using: parameters)
        
        // { [weak self] results, changes in ... } : 스캔 결과가 나올 때마다 실행될 동작(클로저)입니다.
        browser?.browseResultsChangedHandler = { [weak self] results, changes in
            for result in results { // 스캔된 기기 리스트(results)를 하나씩 까봅니다.
                if case NWEndpoint.service(let name, let _type, let domain, let _interface) = result.endpoint {
                    if name == "devdeck" { // 우리가 찾던 맥북 이름("devdeck")이면
                        DispatchQueue.main.async { // 화면(UI) 변경은 무조건 메인 스레드에서 해야 합니다.
                            // 주소를 조합(String Interpolation: \(변수))해서 저장합니다.
                            self?.serverURL = "http://\(name).\(domain):3000"
                            self?.checkServerStatus() // 찾았으니 핑 날려보기!
                        }
                    }
                }
            }
        }
        browser?.start(queue: .main) // 스캐너 기계를 켜라!
    }
    */
    
    // MARK: - 2. 서버 상태 체크 API 요청
    // func checkServerStatus(): 서버가 살아있는지 검사하는 함수 선언입니다.
    func checkServerStatus() {
        
        // guard let: "오른쪽 값이 안전하게 존재하는지 검사(guard)해보고, 없으면 그냥 함수를 강제 종료(return)해라!" 라는 문지기 역할입니다.
        // URL(string: ...): 글자 주소를 실제 인터넷 주소(URL) 타입으로 변환합니다. 변환에 실패하면 문지기가 막습니다.
        guard let url = URL(string: "\(serverURL)/api/action/status") else { return }
        
        // var request: 편지봉투(URLRequest)를 만듭니다. (안에 내용물이나 헤더를 바꿀 수 있도록 var로 선언)
        var request = URLRequest(url: url)
        
        // request.setValue: 편지봉투의 헤더(Header) 부분에 암호를 적습니다.
        // (localtunnel의 "피싱 해커입니까?" 보안 경고창을 통과하기 위한 암호입니다)
        request.setValue("true", forHTTPHeaderField: "Bypass-Tunnel-Reminder")
        
        // 🚨 [weak self] 의 의미 (좀비 메모리 방지)
        // 네트워크 통신은 우체부가 심부름을 다녀오는 것이라 몇 초가 걸릴 수 있습니다.
        // 만약 유저가 기다리다 지쳐서 앱 화면을 닫아버리면 이 NetworkManager(self)도 메모리에서 삭제(퇴근)되어야 하는데,
        // weak(약하게 잡기)를 쓰지 않으면 우체부가 사장님(self)의 바짓가랑이를 꽉 잡고 안 놔줘서 영원히 메모리에 남는 '좀비(Memory Leak)'가 됩니다.
        // 즉, "우체부야, 심부름 마치고 돌아왔을 때 내가 이미 지워지고(퇴근하고) 없으면 쿨하게 잊어버려라" 라는 필수 안전장치입니다!
        
        // URLSession.shared.dataTask: 우체부에게 편지(request)를 쥐여주고 맥북 서버에 다녀오라고 심부름을 보냅니다.
        // { data, response, error in ... } : 우체부가 돌아오면 가져올 결과물 3가지 상자입니다.
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            
            // DispatchQueue.main.async: "이 안에 있는 코드는 메인 스레드(화면 그리기 전담 부서)로 당장 보내서 비동기로 실행해라!"
            // ⭐️ 매우 중요: self?.isConnected 값을 바꿀 건데, 이 값이 바뀌면 화면(뷰)이 즉시 새로고침 되기 때문에 반드시 메인 스레드에서 해야 합니다.
            DispatchQueue.main.async {
                
                // if let: "response 상자를 뜯어봐서 HTTPURLResponse 모양인지 확인하고, 맞으면 httpResponse 라는 새 이름표를 붙여줘라."
                // , (콤마): 그리고(AND) 라는 뜻입니다.
                // httpResponse.statusCode == 200: 서버의 응답 코드가 200(정상 성공)이랑 똑같은가?
                if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                    self?.isConnected = true // 모든 조건 통과! 초록불 켜라!
                } else {
                    self?.isConnected = false // 실패! 빨간불 켜라!
                }
            }
        }.resume() // .resume() : "준비 끝! 우체부야 지금 바로 출발해라!" 라는 명령어입니다. (이게 없으면 출발을 안 함)
    }
    
    // MARK: - 3. 앱 및 명령어 실행 API 요청
    // type(앱/명령어), target(계산기/포트번호) 2가지 재료를 받아서 실행합니다.
    func executeAction(type: String, target: String) {
        
        // print(): 디버깅(오류 찾기)을 위해 엑스코드(Xcode) 하단 콘솔창에 로그 글자를 찍어주는 함수입니다.
        // \(변수): 문자열 안에 변수값을 끼워 넣는(문자열 보간법) 문법입니다.
        print("\n🚀 [아이폰] 서버로 명령 전송 시도 - 타입: \(type), 대상: \(target)")
        
        // 목적지 URL 검사 (유효하지 않은 글자면 강제 종료)
        guard let url = URL(string: "\(serverURL)/api/action/open") else { return }
        
        var request = URLRequest(url: url)
        
        // request.httpMethod: 기본값은 GET(단순 정보 가져오기)인데, 우리는 데이터를 보내서 뭔가 실행시킬 거니까 POST로 바꿉니다.
        request.httpMethod = "POST" 
        
        // "내가 지금 보내는 편지 내용물은 JSON 데이터 포맷이야!" 라고 서버에 미리 친절히 알려줍니다.
        request.setValue("application/json", forHTTPHeaderField: "Content-Type") 
        request.setValue("true", forHTTPHeaderField: "Bypass-Tunnel-Reminder") // localtunnel 보안 우회 암호
        
        // let body: 편지 내용물을 담을 딕셔너리([String: String])를 만듭니다. (Key와 Value로 이루어진 사전 형태)
        let body: [String: String] = [
            "actionType": type, // 예: "app" 
            
            // 삼항 연산자: type이 "app" 이면 Key값을 "appId"로 하고, 아니면 "command"로 해라!
            // 밸류(값)로는 target(예: "Calculator")을 넣어라!
            type == "app" ? "appId" : "command": target 
        ]
        
        // try? : "에러가 날 수도 있는 위험한 작업인데, 에러 나면 앱 튕기지 말고 그냥 빈칸(nil)으로 넘어가라" 라는 뜻입니다.
        // JSONEncoder().encode(body): 방금 만든 딕셔너리를 네트워크 통신망을 탈 수 있는 바이너리(0과 1) JSON 형태로 압축합니다.
        request.httpBody = try? JSONEncoder().encode(body)
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            
            // if let error = error: "error 상자를 뜯어봤는데 에러 내용이 들어있다면(서버 문턱도 못 밟은 경우)"
            if let error = error {
                // error.localizedDescription: 에러의 원인을 사람이 읽을 수 있는 언어로 번역해서 출력해라.
                print("🛑 [아이폰] 명령어 전송 에러: \(error.localizedDescription)")
            } else {
                // 에러 상자가 비어있다면 무사히 서버에 배달된 것!
                print("✅ [아이폰] 명령어 전송 완료 - 서버 수신 성공")
            }
        }.resume() // 출발!
    }
}
