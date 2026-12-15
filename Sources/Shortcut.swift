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
        if d.string(forKey: "shortcut.display") != nil {
            // 표시 글자는 키 코드에서 다시 만든다. 예전에 한글 입력 상태로 저장된 "ㅇ"도 "D"로 보인다
            let code = UInt32(d.integer(forKey: "shortcut.keyCode"))
            let mods = UInt32(d.integer(forKey: "shortcut.modifiers"))
            shortcut = Shortcut(keyCode: code, modifiers: mods, display: Self.symbols(mods) + Self.keyName(code))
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
        if flags.contains(.control) { carbon |= UInt32(controlKey) }
        if flags.contains(.option)  { carbon |= UInt32(optionKey) }
        if flags.contains(.shift)   { carbon |= UInt32(shiftKey) }
        if flags.contains(.command) { carbon |= UInt32(cmdKey) }

        let code = UInt32(event.keyCode)
        return Shortcut(keyCode: code, modifiers: carbon, display: symbols(carbon) + keyName(code))
    }

    private static func symbols(_ carbon: UInt32) -> String {
        var s = ""
        if carbon & UInt32(controlKey) != 0 { s += "⌃" }
        if carbon & UInt32(optionKey) != 0  { s += "⌥" }
        if carbon & UInt32(shiftKey) != 0   { s += "⇧" }
        if carbon & UInt32(cmdKey) != 0     { s += "⌘" }
        return s
    }

    /// 단축키는 글자가 아니라 자판 위 키 자리(키 코드)로 등록되므로, 한글 입력 중에도 영문 입력 중에도 똑같이 동작한다.
    /// 그래서 이름도 입력 언어와 상관없이 영문 자판 기준 글자(D 등)로 보여 준다.
    private static func keyName(_ keyCode: UInt32) -> String {
        switch Int(keyCode) {
        case kVK_Space: return "Space"
        case kVK_Return: return "↩"
        case kVK_Tab: return "⇥"
        case kVK_LeftArrow: return "←"
        case kVK_RightArrow: return "→"
        case kVK_UpArrow: return "↑"
        case kVK_DownArrow: return "↓"
        default:
            return asciiCharacter(keyCode)?.uppercased() ?? "?"
        }
    }

    /// 현재 쓰는 영문 자판(한글 입력 중이어도 그 짝인 영문 자판)에서 이 키가 내는 글자
    private static func asciiCharacter(_ keyCode: UInt32) -> String? {
        guard let source = TISCopyCurrentASCIICapableKeyboardLayoutInputSource()?.takeRetainedValue(),
              let ptr = TISGetInputSourceProperty(source, kTISPropertyUnicodeKeyLayoutData) else { return nil }
        let data = Unmanaged<CFData>.fromOpaque(ptr).takeUnretainedValue() as Data
        return data.withUnsafeBytes { raw -> String? in
            guard let layout = raw.baseAddress?.assumingMemoryBound(to: UCKeyboardLayout.self) else { return nil }
            var dead: UInt32 = 0
            var chars = [UniChar](repeating: 0, count: 4)
            var len = 0
            let err = UCKeyTranslate(layout, UInt16(keyCode), UInt16(kUCKeyActionDisplay), 0, UInt32(LMGetKbdType()),
                                     OptionBits(kUCKeyTranslateNoDeadKeysBit), &dead, chars.count, &len, &chars)
            guard err == noErr, len > 0 else { return nil }
            return String(utf16CodeUnits: chars, count: len)
        }
    }
}
