import SwiftUI // 애플의 최신 화면 그리기 도구(프레임워크)를 가져옵니다(import).
import Foundation // 날짜, 문자열, 번역 등 Swift의 기본 핵심 기능들을 가져옵니다.

// MARK: - 1. 다국어 폴백(대체) 헬퍼 함수
// func: 함수(기능)를 선언하겠다는 키워드입니다.
// localizedString: 우리가 마음대로 지은 이 함수의 이름입니다.
// (_ key: String, fallback: String): 이 함수가 받을 재료(매개변수)들입니다.
//   - _ (언더바): 나중에 이 함수를 쓸 때 'key:' 라는 이름표를 생략해도 되게 해주는 기호입니다.
//   - key: 찾을 번역본의 이름표입니다. (타입은 String, 즉 문자열)
//   - fallback: 번역본을 못 찾았을 때 대신 쓸 예비용 텍스트입니다.
// -> String: 이 함수가 일을 끝내고 최종적으로 반환할(뱉어낼) 결과물의 타입이 문자열(String)이라는 뜻입니다.
func localizedString(_ key: String, fallback: String) -> String {
    
    // let: 값이 절대 변하지 않는 상수(상자)를 만들겠다는 뜻입니다. (변하는 값은 var를 씁니다)
    // localizedValue: 우리가 만든 상자의 이름입니다.
    // = : 오른쪽의 결과값을 왼쪽 상자에 집어넣으라는 '대입 연산자'입니다. (같다는 뜻이 아님!)
    // NSLocalizedString(키, comment: ""): 시스템 내부 번역 사전에서 '키'를 찾아주는 애플 기본 함수입니다.
    let localizedValue = NSLocalizedString(key, comment: "")
    
    // return: "이 값을 최종 결과물로 내뱉고 함수를 끝내라!" 라는 뜻입니다.
    // == : "왼쪽과 오른쪽이 완벽하게 똑같은가?" 라고 물어보는 비교 기호입니다. (같으면 true, 다르면 false)
    // ? : 삼항 연산자의 질문 기호입니다. "앞의 조건이 참(true)이야?" 라고 묻습니다.
    // : : 삼항 연산자의 선택 기호입니다. (조건이 참이면 앞부분(fallback)을, 거짓이면 뒷부분(localizedValue)을 선택)
    // 풀이: 번역을 못 찾아서 뱉어낸 값(localizedValue)이 찾던 이름표(key)와 똑같아? 
    //       맞으면 땜빵용(fallback)을 쓰고, 아니면 번역된 값(localizedValue)을 써라!
    return localizedValue == key ? fallback : localizedValue
}

// MARK: - 2. 커스텀 버튼 스타일
// struct: 구조체(관련된 데이터와 기능들을 하나로 묶은 설계도)를 만들겠다는 뜻입니다.
// ScaleButtonStyle: 우리가 지은 구조체의 이름입니다.
// : ButtonStyle : "이 구조체는 애플이 정해둔 ButtonStyle(버튼 꾸미기 규칙)을 반드시 따를 것이다" 라는 뜻(프로토콜 채택)입니다.
struct ScaleButtonStyle: ButtonStyle {
    
    // func makeBody: ButtonStyle 규칙에 의해 무조건 만들어야 하는 함수입니다. 버튼이 화면에 그려질 때 자동으로 불립니다.
    // configuration: 버튼이 지금 눌렸는지 안 눌렸는지 등의 '상태 정보'가 담긴 보따리입니다.
    // -> some View: "뭔지 정확히는 모르겠지만(some), 아무튼 화면에 그릴 수 있는 뷰(View) 덩어리를 뱉어낼게" 라는 뜻입니다.
    func makeBody(configuration: Configuration) -> some View {
        
        configuration.label // .label은 우리가 뷰에서 예쁘게 색칠한 버튼의 '원래 껍데기 모습'을 꺼내옵니다.
            
            // .scaleEffect: 껍데기의 크기를 몇 배로 키우거나 줄일지 정하는 돋보기 같은 기능입니다.
            // configuration.isPressed: 유저가 지금 손가락으로 버튼을 누르고 있는 상태인가? (true / false)
            // ? 0.92 : 1.0 -> 누르고 있으면 0.92(92%) 크기로 줄이고, 손을 떼면 1.0(100% 원래 크기)로 둬라.
            .scaleEffect(configuration.isPressed ? 0.92 : 1.0) 
            
            // .animation: 크기가 변할 때 뚝뚝 끊기지 않고 부드럽게 변하도록 마법을 겁니다.
            // .easeInOut: 처음과 끝은 천천히, 중간은 빠르게(자연스럽게) 움직이는 애니메이션 종류입니다.
            // duration: 0.1: 그 움직임이 0.1초 동안 아주 빠르게 일어나게 합니다.
            // value: configuration.isPressed: 눌림 상태(isPressed)값이 변할 때마다 이 애니메이션을 발동시켜라!
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}
