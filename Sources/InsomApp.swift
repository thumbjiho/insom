import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    let blocker = SleepBlocker()
    let shortcuts = ShortcutStore()

    override init() {
        super.init()
        shortcuts.onPress = { [blocker] in blocker.toggle() }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }
}

@main
struct InsomApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var delegate
    @AppStorage("ui.menuBarIcon") private var showMenuBarIcon = true
    /// 실제로 메뉴 막대에 넣을지. macOS가 아이콘을 숨기면 SwiftUI가 이 값을 끄는데,
    /// 설정값에 바로 묶으면 설정이 꺼졌다 켜졌다를 무한 반복하므로 따로 둔다.
    @State private var menuBarInserted = UserDefaults.standard.object(forKey: "ui.menuBarIcon") as? Bool ?? true

    var body: some Scene {
        Window("INSOM", id: "main") {
            ContentView(blocker: delegate.blocker)
                .preferredColorScheme(.dark)
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)

        Settings {
            SettingsView(store: delegate.shortcuts)
        }
        .commands {
            CommandGroup(replacing: .appSettings) { SettingsButton() }
        }

        MenuBarExtra(isInserted: $menuBarInserted) {
            StatusMenu(blocker: delegate.blocker)
        } label: {
            StatusIcon(blocker: delegate.blocker)
        }
        .onChange(of: showMenuBarIcon) { menuBarInserted = showMenuBarIcon }
    }
}

/// 메뉴 막대 아이콘: 켜짐은 꽉 찬 원, 꺼짐은 빈 원.
struct StatusIcon: View {
    @ObservedObject var blocker: SleepBlocker

    var body: some View {
        Image(systemName: blocker.isOn ? "circle.fill" : "circle")
    }
}

struct StatusMenu: View {
    @ObservedObject var blocker: SleepBlocker
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Button(blocker.isOn ? "끄기" : "켜기") { blocker.toggle() }
        Button("창 열기") {
            openWindow(id: "main")
            NSApp.activate()
        }
        Divider()
        SettingsButton()
        Button("종료") { NSApp.terminate(nil) }
            .keyboardShortcut("q")
    }

}

/// 설정 열기. 앱이 뒤에 있으면 설정 창이 다른 창 뒤에 가려지므로,
/// 앱을 앞으로 가져오고 이미 열려 있던 창도 맨 앞으로 올린다.
/// 메뉴 막대 메뉴와 앱 메뉴(⌘,)가 함께 쓴다.
struct SettingsButton: View {
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        Button("설정…") {
            NSApp.activate(ignoringOtherApps: true)
            openSettings()
            DispatchQueue.main.async {
                NSApp.windows
                    .first { $0.identifier?.rawValue == "com_apple_SwiftUI_Settings_window" }?
                    .makeKeyAndOrderFront(nil)
            }
        }
        .keyboardShortcut(",")
    }
}
