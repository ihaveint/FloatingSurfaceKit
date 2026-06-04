import AppKit
import SwiftUI

public final class FloatingPanelHostingView<Content: View>: NSHostingView<Content> {
    public required init(rootView: Content) {
        super.init(rootView: rootView)
        configureTransparency()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override var isOpaque: Bool { false }

    public override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        configureTransparency()
        window?.isOpaque = false
        window?.backgroundColor = .clear
    }

    private func configureTransparency() {
        wantsLayer = true
        layer?.backgroundColor = NSColor.clear.cgColor
        layer?.isOpaque = false
    }
}

public enum FloatingPanelShadow {
    public static let padding: CGFloat = 44

    public static func panelSize(for visibleSize: NSSize, padding: CGFloat = Self.padding) -> NSSize {
        NSSize(
            width: visibleSize.width + padding * 2,
            height: visibleSize.height + padding * 2
        )
    }

    public static func panelFrame(forVisibleFrame visibleFrame: NSRect, padding: CGFloat = Self.padding) -> NSRect {
        NSRect(
            x: visibleFrame.minX - padding,
            y: visibleFrame.minY - padding,
            width: visibleFrame.width + padding * 2,
            height: visibleFrame.height + padding * 2
        )
    }

    public static func panelOrigin(forVisibleOrigin visibleOrigin: NSPoint, padding: CGFloat = Self.padding) -> NSPoint {
        NSPoint(x: visibleOrigin.x - padding, y: visibleOrigin.y - padding)
    }

    public static func visibleFrame(forPanelFrame panelFrame: NSRect, padding: CGFloat = Self.padding) -> NSRect {
        panelFrame.insetBy(dx: padding, dy: padding)
    }

    public static func visibleFrame(for panel: NSPanel, padding: CGFloat = Self.padding) -> NSRect {
        visibleFrame(forPanelFrame: panel.frame, padding: padding)
    }

    public static func distance(from point: NSPoint, to rect: NSRect) -> CGFloat {
        let dx: CGFloat
        if point.x < rect.minX {
            dx = rect.minX - point.x
        } else if point.x > rect.maxX {
            dx = point.x - rect.maxX
        } else {
            dx = 0
        }

        let dy: CGFloat
        if point.y < rect.minY {
            dy = rect.minY - point.y
        } else if point.y > rect.maxY {
            dy = point.y - rect.maxY
        } else {
            dy = 0
        }

        return hypot(dx, dy)
    }
}

public enum FloatingSurfaceShadowStyle {
    case panel
    case menu
    case badge(Color)
}

private struct FloatingSurfaceShadowModifier: ViewModifier {
    let style: FloatingSurfaceShadowStyle

    func body(content: Content) -> some View {
        switch style {
        case .panel:
            content
                .shadow(color: Color.black.opacity(0.22), radius: 12, x: 0, y: 5)
                .shadow(color: Color.black.opacity(0.12), radius: 3, x: 0, y: 1)
        case .menu:
            content
                .shadow(color: Color.black.opacity(0.26), radius: 12, x: 0, y: 5)
                .shadow(color: Color.black.opacity(0.14), radius: 4, x: 0, y: 1)
        case .badge(let color):
            content
                .shadow(color: color.opacity(0.45), radius: 8, x: 0, y: 2)
                .shadow(color: Color.black.opacity(0.25), radius: 3, x: 0, y: 1)
        }
    }
}

public extension View {
    func floatingSurfaceShadow(_ style: FloatingSurfaceShadowStyle = .panel) -> some View {
        modifier(FloatingSurfaceShadowModifier(style: style))
    }

    func floatingPanelShadowPadding(_ padding: CGFloat = FloatingPanelShadow.padding) -> some View {
        self.padding(padding)
    }
}

public extension NSPanel {
    func useTransparentFloatingContentHost() {
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
    }
}
