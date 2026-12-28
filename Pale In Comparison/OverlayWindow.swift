import AppKit

/// A click-through window that covers one display with the filter.
final class OverlayWindow: NSWindow {
    private let color = CALayer()
    private let grain = CALayer()
    private let vignette = CAGradientLayer()

    init(screen: NSScreen) {
        super.init(contentRect: screen.frame, styleMask: .borderless, backing: .buffered, defer: false)
        isReleasedWhenClosed = false  // Otherwise close() releases the window twice and crashes.
        level = NSWindow.Level(NSWindow.Level.mainMenu.rawValue - 1)  // Keeps the menu bar clear.
        ignoresMouseEvents = true
        isOpaque = false
        hasShadow = false
        backgroundColor = .clear
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]

        grain.contents = Self.noise(screen.frame.size)
        grain.magnificationFilter = .nearest
        vignette.type = .radial
        vignette.startPoint = CGPoint(x: 0.5, y: 0.5)
        vignette.endPoint = CGPoint(x: 1.21, y: 1.21)  // Reaches full strength at the corners.
        // Darkness grows with distance squared. A straight ramp leaves visible rings.
        vignette.colors = stride(from: 0, through: 1, by: 0.05).map { CGColor(gray: 0, alpha: $0 * $0) }

        contentView?.wantsLayer = true
        for layer in [color, grain, vignette] {
            layer.frame = CGRect(origin: .zero, size: screen.frame.size)
            contentView?.layer?.addSublayer(layer)
        }
    }

    func apply(_ settings: PaleSettings, enabled: Bool) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)  // Otherwise every change fades in.
        // Blend from grey (0.5, 0.5, 0.5) to amber (1, 0.75, 0.3).
        let warmth = CGFloat(settings.warmth)
        color.backgroundColor = CGColor(
            srgbRed: 0.5 + 0.5 * warmth, green: 0.5 + 0.25 * warmth, blue: 0.5 - 0.2 * warmth, alpha: 1)
        color.opacity = enabled ? settings.opacity : 0
        grain.opacity = enabled ? settings.grain : 0
        vignette.opacity = enabled ? settings.vignette : 0
        CATransaction.commit()
    }

    /// Random grey pixels, one per point.
    private static func noise(_ size: CGSize) -> CGImage? {
        let width = Int(size.width), height = Int(size.height)
        guard let context = CGContext(
            data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width,
            space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue),
            let pixels = context.data else { return nil }
        arc4random_buf(pixels, width * height)
        return context.makeImage()
    }
}
