import SwiftUI

struct SettingsView: View {
    @ObservedObject var store: ShortcutStore
    @State private var recording = false
    @AppStorage("ui.ballSize") private var ballStep = SizeStep.medium
    @AppStorage("ui.padding") private var paddingStep = SizeStep.medium
    @AppStorage("ui.autoHide") private var autoHide = true
    @AppStorage("ui.pinnedTime") private var pinnedTime = false
    @AppStorage("ui.ballColor") private var ballColor = 0
    @AppStorage("ui.breathing") private var breathing = true
    @AppStorage("ui.menuBarIcon") private var showMenuBarIcon = true
    @State private var monitor: Any?

    var body: some View {
        Form {
            LabeledContent {
                HStack(spacing: 8) {
                    Button(action: toggleRecording) {
                        Text(label)
                            .font(.system(size: 13))
                            .foregroundStyle(recording ? Color.accentColor : .primary)
                            .frame(minWidth: 120)
                    }
                    if store.shortcut != nil && !recording {
                        Button("지우기") { store.shortcut = nil }
                            .font(.system(size: 13))
                    }
                }
            } label: {
                Text("켜기/끄기 단축키")
                    .font(.system(size: 13))
            }

            Picker("공 크기", selection: $ballStep) {
                ForEach(SizeStep.allCases) { Text($0.ballLabel).tag($0) }
            }
            .pickerStyle(.segmented)

            Picker("여백", selection: $paddingStep) {
                ForEach(SizeStep.allCases) { Text($0.paddingLabel).tag($0) }
            }
            .pickerStyle(.segmented)

            LabeledContent("공 색상") {
                // 위 줄은 밝은 색, 아래 줄은 짙은 색. 마지막 칸은 하양과 검정
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(0..<2, id: \.self) { row in
                        HStack(spacing: 6) {
                            ForEach(0..<8, id: \.self) { col in
                                swatchButton(col * 2 + row)
                            }
                        }
                    }
                }
                // 라벨 "공 색상"이 첫 줄 높이에 오도록 기준선을 첫 줄 가운데쯤에 둔다
                .alignmentGuide(.firstTextBaseline) { _ in 17 }
                .alignmentGuide(.lastTextBaseline) { _ in 17 }
            }

            Toggle("일렁거림", isOn: $breathing)
                .help("공 둘레 빛이 숨 쉬듯 움직입니다. 끄면 그리기 부담이 줄어듭니다")
            Toggle("배경 투명하게", isOn: $autoHide)
                .help("마우스를 올리지 않으면 빨간 공만 보입니다")
            Toggle("시간 항상 표시", isOn: $pinnedTime)
                .help("창이 숨어 있어도 공 아래에 시간이 공과 같은 색으로 보입니다")
            Toggle("메뉴 막대에 아이콘 보기", isOn: $showMenuBarIcon)
        }
        // 내용 폭에 맞춰 창 크기를 정해 좌우 여백을 같게 둔다
        .padding(.horizontal, 28)
        .padding(.vertical, 20)
        .fixedSize()
        .onDisappear(perform: stopRecording)
    }

    private func swatchButton(_ i: Int) -> some View {
        let c = BallColor.all[i]
        return Button { ballColor = i } label: {
            Circle()
                .fill(Color(red: c.r, green: c.g, blue: c.b))
                .frame(width: 20, height: 20)
                // 하양·검정이 설정 창 바탕에 묻히지 않도록 얇은 테두리
                .overlay(Circle().strokeBorder(Color.primary.opacity(0.18), lineWidth: 0.5))
                .overlay(Circle().stroke(Color.primary, lineWidth: ballColor == i ? 2 : 0).padding(-3))
                .padding(3)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .help(c.name)
        .accessibilityLabel(c.name)
    }

    private var label: String {
        if recording { return "키를 누르세요" }
        return store.shortcut?.display ?? "설정"
    }

    private func toggleRecording() {
        recording ? stopRecording() : startRecording()
    }

    private func startRecording() {
        recording = true
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            if event.keyCode == 53 { stopRecording(); return nil }   // Esc: 취소
            if let s = ShortcutStore.make(from: event) {
                store.shortcut = s
                stopRecording()
            } else {
                NSSound.beep()
            }
            return nil
        }
    }

    private func stopRecording() {
        recording = false
        if let m = monitor { NSEvent.removeMonitor(m); monitor = nil }
    }
}
