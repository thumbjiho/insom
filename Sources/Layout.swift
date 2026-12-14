import CoreGraphics

/// 설정에서 고르는 3단계 크기. 공 크기와 여백에 함께 쓴다.
enum SizeStep: Int, CaseIterable, Identifiable {
    case small, medium, large
    var id: Int { rawValue }

    var ballLabel: String { ["작게", "보통", "크게"][rawValue] }
    var paddingLabel: String { ["좁게", "보통", "넓게"][rawValue] }

    /// 공 지름
    var ball: CGFloat { [72, 96, 128][rawValue] }
    /// 공 좌우 여백
    var padding: CGFloat { [44, 82, 120][rawValue] }
}

enum WindowLayout {
    /// 제목줄 높이. 창 내용은 이 아래쪽 영역 기준으로 가운데 놓인다.
    static let titleBar: CGFloat = 32

    static let pin: CGFloat = 28       // 잠금 버튼 지름
    static let pinGap: CGFloat = 12    // 잠금 버튼과 공 사이
    static let textGap: CGFloat = 8    // 공과 글자 사이
    static let text: CGFloat = 20      // 시간 글자 한 줄

    /// 창 높이는 제목줄 + 위아래 여백 + 잠금 버튼·공·글자를 쌓은 높이.
    /// 위아래 여백은 좌우 여백의 절반이라 여백이 좁아도 잠금 버튼이 제목줄을 침범하지 않는다.
    static func size(ball: SizeStep, padding: SizeStep) -> CGSize {
        let width = ball.ball + padding.padding * 2
        let stack = pin + pinGap + ball.ball + textGap + text
        return CGSize(width: width, height: titleBar + padding.padding + stack)
    }
}

/// 공 색상. 빨주노초파남보 일곱 색마다 밝은 색과 짙은 색 두 가지.
enum BallColor {
    struct Swatch { let name: String; let r: Double, g: Double, b: Double }

    static let all: [Swatch] = [
        Swatch(name: "빨강",      r: 0.92, g: 0.20, b: 0.20),
        Swatch(name: "짙은 빨강", r: 0.70, g: 0.12, b: 0.16),
        Swatch(name: "주황",      r: 1.00, g: 0.55, b: 0.15),
        Swatch(name: "짙은 주황", r: 0.84, g: 0.37, b: 0.06),
        Swatch(name: "노랑",      r: 1.00, g: 0.83, b: 0.25),
        Swatch(name: "짙은 노랑", r: 0.86, g: 0.64, b: 0.00),
        Swatch(name: "연두",      r: 0.55, g: 0.85, b: 0.30),
        Swatch(name: "짙은 초록", r: 0.16, g: 0.58, b: 0.30),
        Swatch(name: "하늘",      r: 0.25, g: 0.66, b: 0.96),
        Swatch(name: "짙은 파랑", r: 0.12, g: 0.37, b: 0.82),
        Swatch(name: "남색",      r: 0.36, g: 0.37, b: 0.88),
        Swatch(name: "짙은 남색", r: 0.18, g: 0.19, b: 0.57),
        Swatch(name: "보라",      r: 0.69, g: 0.38, b: 0.91),
        Swatch(name: "짙은 보라", r: 0.47, g: 0.18, b: 0.72),
        Swatch(name: "하양",      r: 1.00, g: 1.00, b: 1.00),
        Swatch(name: "검정",      r: 0.00, g: 0.00, b: 0.00),
    ]

    static func swatch(_ i: Int) -> Swatch { all[(0..<all.count).contains(i) ? i : 0] }
}
