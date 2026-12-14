import AppKit
import Carbon.HIToolbox

/// 전역 단축키. Carbon RegisterEventHotKey 를 써서 손쉬운 사용 권한 없이 동작한다.
final class ShortcutStore: ObservableObject {
    struct Shortcut: Equatable {
        var keyCode: UInt32
        var modifiers: UInt32   // Carbon 수정키 플래그
        var display: String
    }

    @Published var shortcut: Shortcut? {
        didSet { save(); register() }
    }

    var onPress: () -> Void = {}
    private var hotKeyRef: EventHotKeyRef?
    private static weak var current: ShortcutStore?

    init() {
        let d = UserDefaults.standard
        if let display = d.string(forKey: "shortcut.display") {
            shortcut = Shortcut(keyCode: UInt32(d.integer(forKey: "shortcut.keyCode")),
                                modifiers: UInt32(d.integer(forKey: "shortcut.modifiers")),
                                display: display)
        }
        ShortcutStore.current = self
        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, _, _ in
            DispatchQueue.main.async { ShortcutStore.current?.onPress() }
            return noErr
        }, 1, &spec, nil, nil)
        register()
    }

    private func register() {
        if let ref = hotKeyRef { UnregisterEventHotKey(ref); hotKeyRef = nil }
        guard let s = shortcut else { return }
        let id = EventHotKeyID(signature: OSType(0x454D4252), id: 1)
        RegisterEventHotKey(s.keyCode, s.modifiers, id, GetApplicationEventTarget(), 0, &hotKeyRef)
    }

    private func save() {
        let d = UserDefaults.standard
        if let s = shortcut {
            d.set(Int(s.keyCode), forKey: "shortcut.keyCode")
            d.set(Int(s.modifiers), forKey: "shortcut.modifiers")
            d.set(s.display, forKey: "shortcut.display")
        } else {
            ["shortcut.keyCode", "shortcut.modifiers", "shortcut.display"].forEach(d.removeObject)
        }
    }

    /// 키 입력을 단축키로 변환. 수정키(⌘⌥⌃) 중 하나는 있어야 한다.
    static func make(from event: NSEvent) -> Shortcut? {
        let flags = event.modifierFlags.intersection([.command, .option, .control, .shift])
        guard !flags.intersection([.command, .option, .control]).isEmpty else { return nil }

        var carbon: UInt32 = 0
        var symbols = ""
        if flags.contains(.control) { carbon |= UInt32(controlKey); symbols += "⌃" }
        if flags.contains(.option)  { carbon |= UInt32(optionKey);  symbols += "⌥" }
        if flags.contains(.shift)   { carbon |= UInt32(shiftKey);   symbols += "⇧" }
        if flags.contains(.command) { carbon |= UInt32(cmdKey);     symbols += "⌘" }

        return Shortcut(keyCode: UInt32(event.keyCode), modifiers: carbon,
                        display: symbols + keyName(event))
    }

    private static func keyName(_ event: NSEvent) -> String {
        switch Int(event.keyCode) {
        case kVK_Space: return "Space"
        case kVK_Return: return "↩"
        case kVK_Tab: return "⇥"
        case kVK_LeftArrow: return "←"
        case kVK_RightArrow: return "→"
        case kVK_UpArrow: return "↑"
        case kVK_DownArrow: return "↓"
        default:
            return (event.charactersIgnoringModifiers ?? "?").uppercased()
        }
    }
}
