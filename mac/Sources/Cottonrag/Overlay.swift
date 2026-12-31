import AppKit
import CottonragCore

/// One click-through window per screen. A backdrop layer, the same kind macOS uses for its own
/// blurs, runs the color matrix on whatever is behind it. The grain is added on top.
///
/// CABackdropLayer and CAFilter are private classes, so each is looked up by name and the app
/// says so plainly if a future macOS removes them. No screen recording permission is involved:
/// the window server does the work and the pixels never reach this app.
final class Overlay {
    let window: NSWindow
    let screen: NSScreen
    private let backdrop: CALayer
    private let light = CALayer(), dark = CALayer()
    private let filterClass: NSObject.Type
    private var matrix: [Float] = []

    init?(_ screen: NSScreen, level: Int = Int(CGWindowLevelForKey(.screenSaverWindow)), capturable: Bool = false) {
        guard let B = NSClassFromString("CABackdropLayer") as? CALayer.Type,
            let F = NSClassFromString("CAFilter") as? NSObject.Type, F.responds(to: Self.makeFilter)
        else { return nil }
        self.screen = screen
        filterClass = F
        backdrop = B.init()
        window = NSWindow(contentRect: screen.frame, styleMask: .borderless, backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = false
        window.ignoresMouseEvents = true
        window.animationBehavior = .none
        window.level = NSWindow.Level(rawValue: level)
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary, .ignoresCycle]
        // Leaves the filter out of screenshots and recordings where macOS honors it.
        window.sharingType = capturable ? .readOnly : .none
        window.setFrame(screen.frame, display: false)

        let view = NSView(frame: NSRect(origin: .zero, size: screen.frame.size))
        view.wantsLayer = true
        window.contentView = view
        for key in ["windowServerAware", "allowsGroupBlending"] {
            let setter = NSSelectorFromString("set" + key.prefix(1).uppercased() + key.dropFirst() + ":")
            if backdrop.responds(to: setter) { backdrop.setValue(key == "windowServerAware", forKey: key) }
        }
        if backdrop.responds(to: NSSelectorFromString("setScale:")) { backdrop.setValue(1.0, forKey: "scale") }
        for l in [backdrop, light, dark] {
            l.frame = view.bounds
            l.actions = ["mask": NSNull(), "filters": NSNull(), "contents": NSNull(), "opacity": NSNull(), "backgroundColor": NSNull()]
            view.layer!.addSublayer(l)
        }
        light.compositingFilter = Self.filter(F, "plusL")
        dark.compositingFilter = Self.filter(F, "plusD")
        makeGrain()
    }

    private static let makeFilter = NSSelectorFromString("filterWithType:")
    private static func filter(_ F: NSObject.Type, _ type: String) -> NSObject? {
        F.perform(makeFilter, with: type)?.takeUnretainedValue() as? NSObject
    }

    func show(_ look: Look, texture: Double, brightness: Double, invert: Bool) {
        let m = look.matrix(invert: invert, brightness: brightness)
        if m != matrix, let f = Self.filter(filterClass, "colorMatrix") {
            matrix = m
            f.setValue(m.withUnsafeBytes { NSValue(bytes: $0.baseAddress!, objCType: "{CAColorMatrix=ffffffffffffffffffff}") }, forKey: "inputColorMatrix")
            backdrop.filters = [f]
        }
        for l in [light, dark] { l.opacity = Float(texture * brightness) }
        if !window.isVisible {
            window.orderFrontRegardless()
            FixedSpace.hold(window)
        }
    }

    func mask(_ area: CGPath?) {
        for l in [backdrop, light, dark] {
            guard let area else { l.mask = nil; continue }
            let shape = (l.mask as? CAShapeLayer) ?? CAShapeLayer()
            shape.actions = ["path": NSNull()]
            shape.frame = l.bounds
            shape.path = area
            if l.mask !== shape { l.mask = shape }
        }
    }

    func close() { window.orderOut(nil) }

    /// Millimetres per pixel, so the grain is the same real size on every screen.
    private var pitch: Double {
        let id = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID ?? CGMainDisplayID()
        let mm = CGDisplayScreenSize(id).width
        let pixels = screen.frame.width * screen.backingScaleFactor
        return mm > 50 ? min(1, max(0.03, mm / pixels)) : 0.265 / screen.backingScaleFactor
    }

    /// Two repeating tiles: what the grain adds and what it takes away.
    private func makeGrain() {
        let pitch = pitch, scale = screen.backingScaleFactor, n = 1024
        DispatchQueue.global(qos: .userInitiated).async { [light, dark] in
            let grain = cottonTile(side: n, pitch: pitch)
            // 0.13 matches Linux; 0.85 stands in for its softer grain on solid ink.
            let k: Float = 0.13 * 0.85 * 255
            func tile(_ value: (Int) -> Float, alpha: Bool) -> CGImage? {
                var px = [UInt8](repeating: 255, count: n * n * 4)
                for i in 0..<n * n {
                    let v = UInt8(max(0, min(255, value(i).rounded())))
                    px[i * 4] = v; px[i * 4 + 1] = v; px[i * 4 + 2] = v
                }
                return CGContext(data: &px, width: n, height: n, bitsPerComponent: 8, bytesPerRow: n * 4,
                    space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)?.makeImage()
            }
            let up = tile({ max(0, grain[$0]) * k }, alpha: true), down = tile({ 255 + min(0, grain[$0]) * k }, alpha: true)
            DispatchQueue.main.async {
                for (layer, image) in [(light, up), (dark, down)] {
                    guard let image else { continue }
                    layer.backgroundColor = NSColor(patternImage: NSImage(cgImage: image, size: NSSize(width: CGFloat(n) / scale, height: CGFloat(n) / scale))).cgColor
                }
            }
        }
    }
}
