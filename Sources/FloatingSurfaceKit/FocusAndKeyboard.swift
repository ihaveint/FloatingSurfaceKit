import AppKit
import SwiftUI

/// Borderless panel that can become key, which SwiftUI text entry in panels needs.
public final class KeyablePanel: NSPanel {
    public var onCancel: (() -> Void)?

    public override var canBecomeKey: Bool { true }
    public override var canBecomeMain: Bool { false }

    public override func cancelOperation(_ sender: Any?) {
        onCancel?()
    }

    public override func performKeyEquivalent(with event: NSEvent) -> Bool {
        if event.keyCode == 53 {
            onCancel?()
            return true
        }
        return super.performKeyEquivalent(with: event)
    }

    public override func keyDown(with event: NSEvent) {
        if event.keyCode == 53 {
            onCancel?()
            return
        }
        super.keyDown(with: event)
    }
}

public extension NSWindow {
    @discardableResult
    func focusFirstEditableText() -> Bool {
        makeKey()
        guard let editableText = contentView?.firstEditableTextInput() else {
            return false
        }
        makeFirstResponder(editableText)
        return true
    }

    func focusFirstEditableText(delays: [TimeInterval]) {
        for delay in delays {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                guard let self, self.isVisible else { return }
                _ = self.focusFirstEditableText()
            }
        }
    }
}

public extension NSView {
    func firstEditableTextInput() -> NSResponder? {
        if let textField = self as? NSTextField, textField.isEditable, textField.isEnabled {
            return textField
        }
        if let textView = self as? NSTextView, textView.isEditable, textView.isSelectable {
            return textView
        }
        for subview in subviews {
            if let editable = subview.firstEditableTextInput() {
                return editable
            }
        }
        return nil
    }
}

public struct KeyMonitor: NSViewRepresentable {
    public let onEscape: () -> Void

    public init(onEscape: @escaping () -> Void) {
        self.onEscape = onEscape
    }

    public func makeNSView(context: Context) -> NSView {
        let view = KeyView()
        view.onEscape = onEscape
        view.installMonitor()
        return view
    }

    public func updateNSView(_ view: NSView, context: Context) {
        guard let keyView = view as? KeyView else { return }
        keyView.onEscape = onEscape
        keyView.installMonitor()
    }

    final class KeyView: NSView {
        var onEscape: (() -> Void)?
        private var monitor: Any?

        override var acceptsFirstResponder: Bool { true }

        deinit {
            if let monitor {
                NSEvent.removeMonitor(monitor)
            }
        }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            installMonitor()
            if window?.firstResponder == nil {
                window?.makeFirstResponder(self)
            }
        }

        func installMonitor() {
            guard monitor == nil else { return }
            monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
                guard let self else { return event }
                guard let window = self.window, event.window === window else { return event }
                if event.keyCode == 53 {
                    self.onEscape?()
                    return nil
                }
                return event
            }
        }

        override func keyDown(with event: NSEvent) {
            if event.keyCode == 53 {
                onEscape?()
                return
            }
            super.keyDown(with: event)
        }
    }
}

public struct FirstTextFieldFocusBridge: NSViewRepresentable {
    public let token: UUID
    public let delays: [TimeInterval]

    public init(token: UUID, delays: [TimeInterval] = [0.0, 0.05, 0.18, 0.32]) {
        self.token = token
        self.delays = delays
    }

    public func makeNSView(context: Context) -> NSView {
        let view = NSView(frame: .zero)
        requestFocus(from: view)
        return view
    }

    public func updateNSView(_ view: NSView, context: Context) {
        requestFocus(from: view)
    }

    private func requestFocus(from view: NSView) {
        for delay in delays {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak view] in
                guard let view, let window = view.window, window.isVisible else { return }
                _ = window.focusFirstEditableText()
            }
        }
    }
}
