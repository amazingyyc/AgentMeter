import AppKit
import Carbon
import SwiftUI

struct GlobalHotKeyRecorder: View {
    let shortcut: GlobalHotKeyShortcut
    let isRecording: Bool
    let recordingPrompt: String
    let onStartRecording: () -> Void
    let onCapture: (GlobalHotKeyShortcut) -> Void
    let onCancel: () -> Void

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(Color.secondary.opacity(0.12))

            Text(isRecording ? recordingPrompt : shortcut.displayString)
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, 8)

            CaptureViewRepresentable(
                isRecording: isRecording,
                onStartRecording: onStartRecording,
                onCapture: onCapture,
                onCancel: onCancel
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(width: 128, height: 30)
        .overlay {
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .strokeBorder(Color.secondary.opacity(0.25), lineWidth: 1)
        }
        .accessibilityElement()
        .accessibilityLabel(isRecording ? recordingPrompt : shortcut.displayString)
        .accessibilityAddTraits(.isButton)
    }
}

private struct CaptureViewRepresentable: NSViewRepresentable {
    let isRecording: Bool
    let onStartRecording: () -> Void
    let onCapture: (GlobalHotKeyShortcut) -> Void
    let onCancel: () -> Void

    func makeNSView(context: Context) -> CaptureView {
        let view = CaptureView(frame: .zero)
        update(view)
        return view
    }

    func updateNSView(_ nsView: CaptureView, context: Context) {
        update(nsView)
        if !isRecording, nsView.window?.firstResponder === nsView {
            nsView.window?.makeFirstResponder(nil)
        }
    }

    private func update(_ view: CaptureView) {
        view.isRecording = isRecording
        view.onStartRecording = onStartRecording
        view.onCapture = onCapture
        view.onCancel = onCancel
    }

    final class CaptureView: NSView {
        var isRecording = false
        var onStartRecording: (() -> Void)?
        var onCapture: ((GlobalHotKeyShortcut) -> Void)?
        var onCancel: (() -> Void)?

        override var acceptsFirstResponder: Bool { true }

        override func mouseDown(with event: NSEvent) {
            if isRecording {
                isRecording = false
                onCancel?()
                window?.makeFirstResponder(nil)
            } else {
                onStartRecording?()
                window?.makeFirstResponder(self)
            }
        }

        override func keyDown(with event: NSEvent) {
            guard isRecording else { return }
            if event.keyCode == UInt16(kVK_Escape) {
                isRecording = false
                onCancel?()
                window?.makeFirstResponder(nil)
                return
            }
            guard let shortcut = GlobalHotKeyShortcut.capture(from: event) else {
                return
            }
            isRecording = false
            onCapture?(shortcut)
            window?.makeFirstResponder(nil)
        }

        override func cancelOperation(_ sender: Any?) {
            isRecording = false
            onCancel?()
            window?.makeFirstResponder(nil)
        }

        override func resignFirstResponder() -> Bool {
            let wasRecording = isRecording
            isRecording = false
            let didResign = super.resignFirstResponder()
            if wasRecording {
                onCancel?()
            }
            return didResign
        }
    }
}
