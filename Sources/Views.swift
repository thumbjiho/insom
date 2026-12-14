import SwiftUI

struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}

/// 켜짐은 고른 색의 원(기본 빨강), 꺼짐은 어두운 회색 원.
struct ToggleButton: View {
    let isOn: Bool
    var diameter: CGFloat = 96
    var tint: Color = ToggleButton.red
    /// 은은한 일렁거림. 끄면 글로우가 멈춰 있어 그리기 부담이 없다.
    var breathing = true
    /// 마우스가 공 위에 있는지. 숨은 창에서는 macOS의 호버 신호가 빠지므로 바깥에서 마우스 위치로 판정해 넘긴다.
    var hovering = false
    let action: () -> Void

    static let red = Color(red: 0.92, green: 0.20, blue: 0.20)

    private var color: Color {
        switch (isOn, hovering) {
        case (true, false):  tint
        case (true, true):   tint.opacity(0.88)
        case (false, false): Color(white: 0.26)
        case (false, true):  Color(white: 0.33)
        }
    }

    /// 주기가 서로 다른 사인파를 겹친 -1...1 값. 박자가 일정하게 반복되지 않아 숨 쉬듯 보인다.
    static func breath(_ t: Double) -> Double {
        let a = sin(t * 2 * .pi / 4.3) * 0.6
        let b = sin(t * 2 * .pi / 6.9 + 1.3) * 0.3
        let c = sin(t * 2 * .pi / 2.7 + 0.7) * 0.1
        return a + b + c
    }

    var body: some View {
        Button(action: action) {
            TimelineView(.animation(minimumInterval: 1.0 / 30, paused: !isOn || !breathing)) { context in
                let b = isOn && breathing ? Self.breath(context.date.timeIntervalSinceReferenceDate) : 0
                ZStack {
                    // 글로우
                    Circle()
                        .fill(tint)
                        .frame(width: diameter, height: diameter)
                        .scaleEffect(1.08 + 0.04 * b)
                        .blur(radius: (26 + 5 * b) * diameter / 96)
                        .opacity(isOn ? 0.6 + 0.12 * b : 0)

                    Circle()
                        .fill(color)
                        .frame(width: diameter, height: diameter)
                        .scaleEffect(1 + 0.015 * b)
                }
            }
            .scaleEffect(hovering ? 1.04 : 1)
            .contentShape(Circle())
        }
        .buttonStyle(PressStyle())
        .animation(.easeOut(duration: 0.3), value: isOn)
        .animation(.easeOut(duration: 0.15), value: hovering)
    }
}

struct ContentView: View {
    @ObservedObject var blocker: SleepBlocker
    @AppStorage("window.pinned") private var pinned = false
    @AppStorage("ui.ballSize") private var ballStep = SizeStep.medium
    @AppStorage("ui.padding") private var paddingStep = SizeStep.medium
    @AppStorage("ui.autoHide") private var autoHide = true
    @AppStorage("ui.pinnedTime") private var pinnedTime = false
    @AppStorage("ui.ballColor") private var ballColor = 0
    @AppStorage("ui.breathing") private var breathing = true
    @State private var dragging = false
    @State private var hoveringWindow = false
    @State private var hoveringBall = false
    /// 창 안에서 공이 차지하는 자리(창 왼쪽 위 기준)
    @State private var ballFrame: CGRect = .zero
    @State private var window: NSWindow?
    @StateObject private var drag = WindowDragState()

    var body: some View {
        VStack(spacing: 0) {
            // 잠금 버튼은 공 바로 위에. 창 높이 계산에 자리가 들어 있어 제목줄과 겹치지 않는다
            PinButton(pinned: pinned) {
                guard !drag.moved else { return }
                pinned.toggle()
            }
            .opacity(hoveringWindow ? 1 : 0)
            .padding(.bottom, WindowLayout.pinGap)

            // 끄는 동안에는 일렁임을 멈춰 창이 부드럽게 따라오게 한다
            ToggleButton(isOn: blocker.isOn, diameter: ballStep.ball, tint: tint, breathing: breathing && !dragging,
                         hovering: hoveringBall && !dragging) {
                guard !drag.moved else { return }
                blocker.toggle()
            }
            .background(GeometryReader { g in
                Color.clear
                    .onAppear { ballFrame = g.frame(in: .global) }
                    .onChange(of: g.frame(in: .global)) { ballFrame = g.frame(in: .global) }
            })
            .padding(.bottom, WindowLayout.textGap)

            TimelineView(.periodic(from: .now, by: 1)) { context in
                Text(blocker.isOn ? elapsed(context.date) : "꺼짐")
                    .font(.system(size: 15, weight: .medium).monospacedDigit())
                    .foregroundStyle(timeRed ? tint : Color(white: 0.6))
            }
            .opacity(showWindow || timeRed ? 1 : 0)
        }
        .offset(y: 16)
        .frame(width: windowSize.width, height: windowSize.height - WindowLayout.titleBar)
        // 제목줄 영역까지 포함한 창 전체 높이의 가운데에 놓는다
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        // 마우스를 올리지 않았을 때는 빨간 공만 남기고 창은 감춘다
        .background(VisualEffect(material: .hudWindow).opacity(showWindow ? 1 : 0))
        .animation(.easeOut(duration: 0.2), value: showWindow)
        .background(FixedWindowSize(size: windowSize) { window = $0 })
        .ignoresSafeArea()
        .contentShape(Rectangle())
        .simultaneousGesture(windowDrag)
        // 숨김 상태의 창은 테두리가 없어 호버 이벤트를 못 받으므로 마우스 위치를 직접 확인한다
        .onReceive(Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()) { _ in
            guard let window, window.isVisible else { return }
            let inside = window.frame.contains(NSEvent.mouseLocation)
            if inside != hoveringWindow { hoveringWindow = inside }
            // 공 호버도 같은 방식으로: 창 안 마우스 위치를 왼쪽 위 기준으로 바꿔 공(원) 안에 있는지 본다
            var onBall = false
            if inside, let height = window.contentView?.bounds.height, ballFrame.width > 0 {
                let p = window.mouseLocationOutsideOfEventStream
                let dx = p.x - ballFrame.midX, dy = (height - p.y) - ballFrame.midY
                onBall = dx * dx + dy * dy <= pow(ballFrame.width / 2, 2)
            }
            if onBall != hoveringBall { hoveringBall = onBall }
        }
        .onChange(of: pinned) { applyPin() }
        .onChange(of: window) { applyPin(); applyChrome() }
        .onChange(of: showWindow) { applyChrome() }
    }

    private var tint: Color {
        let c = BallColor.swatch(ballColor)
        return Color(red: c.r, green: c.g, blue: c.b)
    }

    /// 시간 항상 표시: 창이 숨어 있어도 시간을 공과 같은 색으로 보인다.
    private var timeRed: Bool { pinnedTime && blocker.isOn }

    /// 배경 투명하게가 켜져 있으면 마우스를 올렸을 때만 창을 보인다. 자물쇠는 언제나 호버 때만 보인다.
    private var showWindow: Bool { !autoHide || hoveringWindow }

    private var windowSize: CGSize {
        WindowLayout.size(ball: ballStep, padding: paddingStep)
    }

    /// 창 버튼과 그림자도 호버 상태에 맞춰 보이거나 감춘다.
    private func applyChrome() {
        guard let window else { return }
        let alpha: CGFloat = showWindow ? 1 : 0
        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration = 0.2
            for b in [NSWindow.ButtonType.closeButton, .miniaturizeButton, .zoomButton] {
                window.standardWindowButton(b)?.animator().alphaValue = alpha
            }
        }
        window.hasShadow = showWindow
        // 투명했던 자리는 macOS가 클릭을 뒤로 흘려보내므로, 보일 때는 마우스를 확실히 받고 숨었을 때만 통과시킨다.
        // 호버는 마우스 위치를 직접 확인하므로 숨은 동안에도 감지된다.
        window.ignoresMouseEvents = !showWindow
        window.invalidateShadow()
        // 제목줄 있는 창은 macOS가 위쪽에 밝은 테두리 선을 그린다. 숨김 상태에서는 테두리 없는 창으로 바꿔 선까지 없앤다.
        let frame = window.frame
        if showWindow {
            window.styleMask.insert(.titled)
            window.standardWindowButton(.zoomButton)?.isEnabled = false
        } else {
            window.styleMask.remove(.titled)
        }
        window.setFrame(frame, display: true)
    }

    /// 창 어디를 잡아도 끌어 옮긴다. 버튼 위에서 끌어도 옮겨지고, 그때는 버튼이 눌리지 않는다.
    private var windowDrag: some Gesture {
        DragGesture(minimumDistance: 3, coordinateSpace: .global)
            .onChanged { _ in
                guard let window else { return }
                let mouse = NSEvent.mouseLocation
                if drag.start == nil {
                    drag.start = (mouse, window.frame.origin)
                    drag.moved = true
                    dragging = true
                }
                guard let start = drag.start else { return }
                window.setFrameOrigin(NSPoint(x: start.origin.x + mouse.x - start.mouse.x,
                                              y: start.origin.y + mouse.y - start.mouse.y))
            }
            .onEnded { _ in
                drag.start = nil
                dragging = false
                // 버튼 동작이 같은 마우스 떼기에서 불리므로 한 박자 뒤에 푼다
                DispatchQueue.main.async { drag.moved = false }
            }
    }

    private func applyPin() {
        window?.level = pinned ? .floating : .normal
    }

    private func elapsed(_ now: Date) -> String {
        let s = max(0, Int(now.timeIntervalSince(blocker.since)))
        // 1시간 전에는 1:23, 그 뒤로는 1:02:03
        if s < 3600 { return String(format: "%d:%02d", s / 60, s % 60) }
        return String(format: "%d:%02d:%02d", s / 3600, (s % 3600) / 60, s % 60)
    }
}

final class WindowDragState: ObservableObject {
    var start: (mouse: NSPoint, origin: NSPoint)?
    var moved = false
}

/// 창을 항상 앞에 고정하는 작은 자물쇠 버튼. 창 위에 마우스를 올렸을 때만 보인다.
struct PinButton: View {
    let pinned: Bool
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            Image(systemName: pinned ? "lock.fill" : "lock.open")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(pinned ? Color(white: 0.95) : Color(white: 0.6))
                .frame(width: 28, height: 28)
                .background(Circle().fill(Color(white: hovering ? 0.30 : 0.22)))
                .contentShape(Circle())
        }
        .buttonStyle(PressStyle())
        .onHover { hovering = $0 }
        .help(pinned ? "고정 풀기" : "항상 앞에 고정")
    }
}

/// 창 크기를 고정한다. 크기 조절·확대·전체 화면을 막는다.
struct FixedWindowSize: NSViewRepresentable {
    let size: NSSize
    var onWindow: (NSWindow) -> Void = { _ in }

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async {
            guard let window = view.window else { return }
            window.styleMask.remove(.resizable)
            window.collectionBehavior.insert(.fullScreenNone)
            window.setContentSize(size)
            window.standardWindowButton(.zoomButton)?.isEnabled = false
            // 반투명 배경이 비치도록 창 자체는 투명하게
            window.isOpaque = false
            window.backgroundColor = .clear
            onWindow(window)
        }
        return view
    }

    /// 설정에서 크기를 바꾸면 공이 제자리에 있도록 창 가운데를 기준으로 크기를 바꾼다.
    func updateNSView(_ nsView: NSView, context: Context) {
        guard let window = nsView.window,
              window.contentRect(forFrameRect: window.frame).size != size else { return }
        let old = window.frame
        var frame = window.frameRect(forContentRect: NSRect(origin: .zero, size: size))
        frame.origin = NSPoint(x: old.midX - frame.width / 2, y: old.midY - frame.height / 2)
        window.setFrame(frame, display: true, animate: true)
    }
}

/// 맥 기본 앱처럼 뒤가 흐리게 비치는 반투명 배경.
struct VisualEffect: NSViewRepresentable {
    let material: NSVisualEffectView.Material

    func makeNSView(context: Context) -> NSVisualEffectView {
        let v = NSVisualEffectView()
        v.material = material
        v.blendingMode = .behindWindow
        v.state = .active
        return v
    }

    func updateNSView(_ v: NSVisualEffectView, context: Context) {
        v.material = material
    }
}
