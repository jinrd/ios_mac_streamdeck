import SwiftUI // 애플의 화면 그리기 도구(프레임워크)를 가져옵니다.

// MARK: - 매크로 버튼 데이터 모델
// struct: 구조체(데이터 틀)를 선언합니다. MacroButton이라는 이름의 틀을 만듭니다.
// : Identifiable: "이 구조체는 아이템마다 각각 고유한 신분증을 가질 것이다"라는 약속(프로토콜)입니다. 화면에 리스트를 그릴 때 필수입니다.
struct MacroButton: Identifiable {
    // let: 안 변하는 상수.
    // id: Identifiable 약속을 지키기 위해 무조건 만들어야 하는 이름표입니다.
    // UUID(): 전 세계에서 유일한 랜덤한 긴 문자열(신분증 번호)을 생성하는 함수입니다.
    let id = UUID()                  
    
    // String: 이 변수 안에는 오직 '문자열(글자)'만 들어갈 수 있다는 타입 지정입니다.
    let titleKey: String             // 번역 사전에서 찾을 키값
    let fallbackTitle: String        // 번역 실패 시 땜빵할 한국어
    let icon: String                 // 애플 SF 기호 이름
    let actionType: String           // 백엔드에 보낼 액션 종류 ("app" 등)
    let target: String               // 실제 켤 앱 이름이나 명령어
    
    // Color: 글자가 아니라 SwiftUI의 '색상'이 들어간다는 타입 지정입니다.
    let color: Color                 // 버튼 테마 색상
}

// MARK: - 메인 화면 (UI)
// ContentView: 우리 앱의 첫 화면 이름입니다.
// : View: "이 구조체는 화면에 그려지는 뷰(View) 역할을 할 것이다"라는 뜻입니다.
struct ContentView: View {
    // @StateObject: "내가 이 객체(NetworkManager)의 진짜 주인이다!"라는 뜻의 포장지입니다. 객체의 상태가 변하면 화면을 다시 그립니다.
    // private: "이 변수는 나(ContentView) 혼자만 쓸 거야, 외부 접근 금지!"라는 뜻의 보안 자물쇠입니다.
    // var: 값이 언제든 변할 수 있는 변수 상자입니다.
    @StateObject private var networkManager = NetworkManager()
    
    // let columns: 바둑판(그리드)의 열 모양을 정의하는 상자입니다.
    // [ ] : 배열(리스트)을 묶어주는 대괄호 기호입니다. 안에 아이템이 2개 들어있으니 2개의 열이 됩니다.
    // GridItem(.flexible(), spacing: 16): "유연하게(flexible) 늘어나는 칸을 만들고, 칸 사이 간격(spacing)은 16pt로 해라"
    let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    // 📝 화면에 표시할 앱(App) 전용 버튼 리스트입니다. (맥북에 깔려 있는 유명 앱들을 담았습니다)
    let appButtons: [MacroButton] = [
        MacroButton(titleKey: "btn_safari", fallbackTitle: "사파리", icon: "safari.fill", actionType: "app", target: "Safari", color: .cyan),
        MacroButton(titleKey: "btn_chrome", fallbackTitle: "크롬", icon: "network", actionType: "app", target: "Google Chrome", color: .green),
        MacroButton(titleKey: "btn_vscode", fallbackTitle: "VS Code", icon: "chevron.left.slash.chevron.right", actionType: "app", target: "Visual Studio Code", color: .blue),
        MacroButton(titleKey: "btn_xcode", fallbackTitle: "Xcode", icon: "hammer.fill", actionType: "app", target: "Xcode", color: .blue),
        MacroButton(titleKey: "btn_kakao", fallbackTitle: "카카오톡", icon: "message.fill", actionType: "app", target: "KakaoTalk", color: .yellow),
        MacroButton(titleKey: "btn_discord", fallbackTitle: "디스코드", icon: "gamecontroller.fill", actionType: "app", target: "Discord", color: .purple),
        MacroButton(titleKey: "btn_postman", fallbackTitle: "Postman", icon: "paperplane.fill", actionType: "app", target: "Postman", color: .orange),
        MacroButton(titleKey: "btn_warp", fallbackTitle: "Warp 터미널", icon: "terminal.fill", actionType: "app", target: "Warp", color: .mint),
        MacroButton(titleKey: "btn_obsidian", fallbackTitle: "옵시디언", icon: "doc.text.fill", actionType: "app", target: "Obsidian", color: .purple),
        MacroButton(titleKey: "btn_calc", fallbackTitle: "계산기", icon: "number.circle.fill", actionType: "app", target: "Calculator", color: .orange)
    ]
    
    // 📝 화면에 표시할 사이트 전용 버튼 리스트입니다.
    let siteButtons: [MacroButton] = [
        MacroButton(titleKey: "btn_youtube", fallbackTitle: "유튜브", icon: "play.rectangle.fill", actionType: "command", target: "open https://youtube.com", color: .red),
        MacroButton(titleKey: "btn_google", fallbackTitle: "구글", icon: "magnifyingglass.circle.fill", actionType: "command", target: "open https://google.com", color: .blue),
        MacroButton(titleKey: "btn_naver", fallbackTitle: "네이버", icon: "n.square.fill", actionType: "command", target: "open https://naver.com", color: .green),
        MacroButton(titleKey: "btn_gemini", fallbackTitle: "Gemini ✨", icon: "sparkles", actionType: "command", target: "open https://gemini.google.com", color: .indigo),
        MacroButton(titleKey: "btn_chzzk", fallbackTitle: "치지직", icon: "gamecontroller.fill", actionType: "command", target: "open https://chzzk.naver.com", color: .mint),
        MacroButton(titleKey: "btn_netflix", fallbackTitle: "넷플릭스", icon: "play.tv.fill", actionType: "command", target: "open https://netflix.com", color: .red),
        MacroButton(titleKey: "btn_coupang", fallbackTitle: "쿠팡플레이", icon: "play.circle.fill", actionType: "command", target: "open https://coupangplay.com", color: .blue),
        MacroButton(titleKey: "btn_danawa", fallbackTitle: "다나와", icon: "cart.fill", actionType: "command", target: "open https://danawa.com", color: .orange)
    ]
    
    // 📝 화면에 표시할 터미널 전용(특수 명령어) 버튼 리스트입니다.
    let commandButtons: [MacroButton] = [
        MacroButton(titleKey: "btn_kill_3000", fallbackTitle: "3000포트 킬", icon: "bolt.fill", actionType: "command", target: "lsof -ti:3000 | xargs kill -9", color: .red),
        MacroButton(titleKey: "btn_sleep", fallbackTitle: "화면 끄기", icon: "moon.fill", actionType: "command", target: "pmset displaysleepnow", color: .indigo),
        MacroButton(titleKey: "btn_say", fallbackTitle: "소리치기", icon: "megaphone.fill", actionType: "command", target: "say '코딩 그만하고 빨리 자세요'", color: .pink)
    ]
    
    // var body: some View: 뷰(View)의 필수 요소인 body(본문)입니다. 화면에 그려질 내용들이 들어갑니다.
    var body: some View {
        // NavigationView: 상단 타이틀 바를 만들어주는 네비게이션 껍데기입니다.
        NavigationView {
            
            ZStack {
                Color(UIColor.systemGroupedBackground).ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 16) {
                        
                        // [앱 실행] 카테고리 카드
                        NavigationLink(destination: CategoryDetailView(title: "💻 앱 실행", buttons: appButtons, networkManager: networkManager)) {
                            CategoryCardView(icon: "app.badge.fill", title: "앱 실행", subtitle: "맥북에 설치된 프로그램 열기", color: .blue)
                        }
                        
                        // [사이트 열기] 카테고리 카드
                        NavigationLink(destination: CategoryDetailView(title: "🌐 사이트 열기", buttons: siteButtons, networkManager: networkManager)) {
                            CategoryCardView(icon: "safari.fill", title: "사이트 열기", subtitle: "자주 가는 웹사이트 바로가기", color: .green)
                        }
                        
                        // [터미널 명령어] 카테고리 카드
                        NavigationLink(destination: CategoryDetailView(title: "🔥 터미널 명령어", buttons: commandButtons, networkManager: networkManager)) {
                            CategoryCardView(icon: "terminal.fill", title: "터미널 명령어", subtitle: "맥북 시스템 제어 및 특수 기능", color: .orange)
                        }
                        
                    }
                    .padding()
                }
            }
            .navigationTitle("DevDeck")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack {
                        Circle()
                            .fill(networkManager.isConnected ? Color.green : Color.red)
                            .frame(width: 12, height: 12)
                        Text(networkManager.isConnected ? "Online" : "Offline")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .onAppear {
            networkManager.checkServerStatus()
        }
    }
}

// MARK: - 카테고리 카드 디자인
struct CategoryCardView: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 30))
                .foregroundColor(color)
                .frame(width: 50, height: 50)
                .background(color.opacity(0.1))
                .cornerRadius(12)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.primary)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
        }
        .padding()
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

// MARK: - 카테고리별 세부 화면 (그리드)
struct CategoryDetailView: View {
    let title: String
    let buttons: [MacroButton]
    @ObservedObject var networkManager: NetworkManager
    
    let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    var body: some View {
        ZStack {
            Color(UIColor.systemGroupedBackground).ignoresSafeArea()
            
            ScrollView {
                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(buttons) { button in
                        MacroButtonView(button: button) {
                            let generator = UIImpactFeedbackGenerator(style: .heavy)
                            generator.prepare()
                            generator.impactOccurred()
                            networkManager.executeAction(type: button.actionType, target: button.target)
                        }
                    }
                }
                .padding()
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - 개별 버튼 디자인 (MacroButtonView)
struct MacroButtonView: View {
    let button: MacroButton     
    
    // let action: () -> Void 
    // 이건 변수인데, 문자열이나 숫자가 아니라 '함수(동작)'를 담는 변수입니다.
    // () : "이 동작은 아무런 재료도 필요 없어!" 라는 뜻입니다.
    // -> Void : "이 동작이 끝나도 나한테 아무것도 돌려주지(반환하지) 않아도 돼!" 라는 뜻입니다. (허공의 메아리)
    let action: () -> Void      
    
    var body: some View {
        // Button(action: ...): 유저가 터치할 수 있는 버튼 영역을 만듭니다.
        // action 변수 안에 담긴 동작(아까 위에서 만든 햅틱 + 서버 통신)을 실행합니다.
        Button(action: action) {
            
            // VStack: 위아래(세로)로 요소를 쌓습니다. (spacing 12는 요소 사이의 간격)
            VStack(spacing: 12) {
                // Image(systemName:): 애플이 제공하는 기본 벡터 아이콘을 불러옵니다.
                Image(systemName: button.icon)
                    .font(.system(size: 36, weight: .bold)) // 아이콘도 폰트 취급을 받아서 크기와 굵기를 조절합니다.
                
                // Text: 화면에 글자를 그립니다. 다국어 헬퍼 함수를 호출해서 번역된 글자를 가져옵니다.
                Text(localizedString(button.titleKey, fallback: button.fallbackTitle))
                    .font(.headline) // 두꺼운 헤드라인 폰트 크기
                    .multilineTextAlignment(.center) // 글자가 너무 길어서 2줄이 되면 가운데 정렬을 해라.
            }
            .frame(maxWidth: .infinity, minHeight: 120) // .infinity: 가로는 화면 끝까지 무한히 팽창!
            .background(button.color.opacity(0.15))     // .opacity(0.15): 색상 투명도를 15%로 옅게 만듭니다.
            .foregroundColor(button.color)              // 글자와 아이콘 색상은 투명도 없는 100% 쨍한 색상.
            .cornerRadius(20)                           // 모서리를 둥글게 깎아라. (숫자가 클수록 더 둥글어짐)
            // .overlay: 버튼 위에 투명한 셀로판지나 도형을 하나 덧그리는 기능입니다.
            .overlay(                                   
                // 모서리가 둥근 사각형을 버튼 위에 하나 겹쳐 그립니다.
                RoundedRectangle(cornerRadius: 20)
                    // .stroke: 속을 채우지 말고 테두리 선만 그려라.
                    .stroke(button.color.opacity(0.3), lineWidth: 1)
            )
        }
        // 👉 Helpers.swift에 만들어둔 '눌렀을 때 살짝 작아지는 쫀득한 애니메이션 효과'를 이 버튼에 적용합니다.
        .buttonStyle(ScaleButtonStyle())
    }
}
