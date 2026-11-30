import AppKit
import Carbon

struct GlobalHotKeyShortcut: Codable, Equatable, Sendable {
    var keyCode: UInt32
    var modifiers: UInt32
    var keyLabel: String

    static let defaultTogglePanel = GlobalHotKeyShortcut(
        keyCode: UInt32(kVK_Space),
        modifiers: UInt32(optionKey),
        keyLabel: "Space"
    )

    static let defaultJumpToMostUrgent = GlobalHotKeyShortcut(
        keyCode: UInt32(kVK_Return),
        modifiers: UInt32(optionKey),
        keyLabel: "↵"
    )

    var displayString: String {
        var result = ""
        if modifiers & UInt32(controlKey) != 0 { result += "⌃" }
        if modifiers & UInt32(optionKey) != 0 { result += "⌥" }
        if modifiers & UInt32(shiftKey) != 0 { result += "⇧" }
        if modifiers & UInt32(cmdKey) != 0 { result += "⌘" }
        return result + keyLabel
    }

    func conflicts(with other: GlobalHotKeyShortcut) -> Bool {
        keyCode == other.keyCode && modifiers == other.modifiers
    }

    static func capture(from event: NSEvent) -> GlobalHotKeyShortcut? {
        let flags = event.modifierFlags.intersection([.command, .control, .option, .shift])
        guard !flags.isEmpty, let keyLabel = keyLabel(for: event) else { return nil }

        var modifiers: UInt32 = 0
        if flags.contains(.command) { modifiers |= UInt32(cmdKey) }
        if flags.contains(.control) { modifiers |= UInt32(controlKey) }
        if flags.contains(.option) { modifiers |= UInt32(optionKey) }
        if flags.contains(.shift) { modifiers |= UInt32(shiftKey) }

        return GlobalHotKeyShortcut(
            keyCode: UInt32(event.keyCode),
            modifiers: modifiers,
            keyLabel: keyLabel
        )
    }

    private static func keyLabel(for event: NSEvent) -> String? {
        switch event.keyCode {
        case UInt16(kVK_Space): return "Space"
        case UInt16(kVK_Return): return "↵"
        case UInt16(kVK_ANSI_KeypadEnter): return "⌤"
        case UInt16(kVK_Tab): return "⇥"
        case UInt16(kVK_Delete): return "⌫"
        case UInt16(kVK_ForwardDelete): return "⌦"
        case UInt16(kVK_LeftArrow): return "←"
        case UInt16(kVK_RightArrow): return "→"
        case UInt16(kVK_UpArrow): return "↑"
        case UInt16(kVK_DownArrow): return "↓"
        case UInt16(kVK_F1): return "F1"
        case UInt16(kVK_F2): return "F2"
        case UInt16(kVK_F3): return "F3"
        case UInt16(kVK_F4): return "F4"
        case UInt16(kVK_F5): return "F5"
        case UInt16(kVK_F6): return "F6"
        case UInt16(kVK_F7): return "F7"
        case UInt16(kVK_F8): return "F8"
        case UInt16(kVK_F9): return "F9"
        case UInt16(kVK_F10): return "F10"
        case UInt16(kVK_F11): return "F11"
        case UInt16(kVK_F12): return "F12"
        case UInt16(kVK_F13): return "F13"
        case UInt16(kVK_F14): return "F14"
        case UInt16(kVK_F15): return "F15"
        case UInt16(kVK_F16): return "F16"
        case UInt16(kVK_F17): return "F17"
        case UInt16(kVK_F18): return "F18"
        case UInt16(kVK_F19): return "F19"
        case UInt16(kVK_F20): return "F20"
        case UInt16(kVK_Escape): return nil
        default:
            guard let characters = event.charactersIgnoringModifiers,
                  !characters.isEmpty,
                  !characters.unicodeScalars.allSatisfy({ CharacterSet.controlCharacters.contains($0) }) else {
                return nil
            }
            return characters.uppercased()
        }
    }
}
