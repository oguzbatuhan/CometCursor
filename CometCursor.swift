import Cocoa

// Imlecin arkasında kayan yıldız gibi kısa beyaz ışık izi bırakır.
// Derleme: swiftc -O CometCursor.swift -o CometCursor
// Çalıştırma: ./CometCursor   (menü çubuğunda ✦ simgesi çıkar, oradan kapatılır)

let trailLife: CFTimeInterval = 0.35   // iz ne kadar süre görünür kalsın (saniye)
let maxWidth: CGFloat = 5.0            // başın kalınlığı
let glowBlur: CGFloat = 10.0           // parıltı miktarı

final class TrailView: NSView {
    struct Point { var pt: CGPoint; var t: CFTimeInterval }
    var points: [Point] = []
    var origin: CGPoint = .zero        // bu ekranın global koordinattaki başlangıcı

    override var isOpaque: Bool { false }

    func add(_ p: CGPoint, now: CFTimeInterval) {
        if let last = points.last, hypot(last.pt.x - p.x, last.pt.y - p.y) < 1.0 { return }
        points.append(Point(pt: p, t: now))
    }

    func prune(now: CFTimeInterval) {
        points.removeAll { now - $0.t > trailLife }
    }

    // Fare konumu çoğunlukla tam sayıya yakın adımlarla geldiği için ham iz
    // basamaklı (piksel piksel) görünür. Komşu ortalaması + Catmull-Rom ile
    // pürüzsüz bir eğriye çevirir. Son nokta (imleç) olduğu gibi kalır.
    func smoothed(_ src: [Point]) -> [Point] {
        var sm = src
        if sm.count > 2 {
            for _ in 0..<2 {
                var out = sm
                for i in 1..<(sm.count - 1) {
                    out[i].pt = CGPoint(x: (sm[i - 1].pt.x + 2 * sm[i].pt.x + sm[i + 1].pt.x) / 4,
                                        y: (sm[i - 1].pt.y + 2 * sm[i].pt.y + sm[i + 1].pt.y) / 4)
                }
                sm = out
            }
        }

        let steps = 4
        var dense: [Point] = []
        for i in 0..<(sm.count - 1) {
            let p0 = sm[max(i - 1, 0)].pt, p1 = sm[i].pt
            let p2 = sm[i + 1].pt, p3 = sm[min(i + 2, sm.count - 1)].pt
            for s in 0..<steps {
                let t = CGFloat(s) / CGFloat(steps)
                let t2 = t * t, t3 = t2 * t
                func cr(_ a: CGFloat, _ b: CGFloat, _ c: CGFloat, _ d: CGFloat) -> CGFloat {
                    let a1 = 2 * b
                    let a2 = (-a + c) * t
                    let a3 = (2 * a - 5 * b + 4 * c - d) * t2
                    let a4 = (-a + 3 * b - 3 * c + d) * t3
                    return 0.5 * (a1 + a2 + a3 + a4)
                }
                let pt = CGPoint(x: cr(p0.x, p1.x, p2.x, p3.x), y: cr(p0.y, p1.y, p2.y, p3.y))
                dense.append(Point(pt: pt, t: sm[i].t + (sm[i + 1].t - sm[i].t) * Double(t)))
            }
        }
        dense.append(sm[sm.count - 1])
        return dense
    }

    override func draw(_ dirtyRect: NSRect) {
        guard let ctx = NSGraphicsContext.current?.cgContext else { return }
        ctx.clear(bounds)
        guard self.points.count > 1 else { return }

        let now = CACurrentMediaTime()
        ctx.translateBy(x: -origin.x, y: -origin.y)
        ctx.setAllowsAntialiasing(true)
        ctx.setShouldAntialias(true)
        ctx.interpolationQuality = .high

        let points = smoothed(self.points)   // bu noktadan sonra yumuşatılmış iz kullanılır
        let n = points.count

        // Her nokta için yön (normal) ve yaşa göre incelme oranı
        var normals: [CGPoint] = []
        var ks: [CGFloat] = []
        for i in 0..<n {
            let p0 = points[max(i - 1, 0)].pt
            let p1 = points[min(i + 1, n - 1)].pt
            var dx = p1.x - p0.x, dy = p1.y - p0.y
            let len = hypot(dx, dy)
            if len > 0 { dx /= len; dy /= len }
            normals.append(CGPoint(x: -dy, y: dx))
            ks.append(max(0, 1 - CGFloat((now - points[i].t) / trailLife)))
        }

        // Tek parça, kuyruğa doğru incelen şerit (nokta/boncuk görünümü olmaz)
        func ribbon(_ scale: CGFloat) -> CGPath {
            let path = CGMutablePath()
            var left: [CGPoint] = [], right: [CGPoint] = []
            for i in 0..<n {
                let w = maxWidth * 0.5 * scale * ks[i]
                let p = points[i].pt, nrm = normals[i]
                left.append(CGPoint(x: p.x + nrm.x * w, y: p.y + nrm.y * w))
                right.append(CGPoint(x: p.x - nrm.x * w, y: p.y - nrm.y * w))
            }
            path.move(to: left[0])
            for p in left.dropFirst() { path.addLine(to: p) }
            for p in right.reversed() { path.addLine(to: p) }
            path.closeSubpath()
            return path
        }

        let space = CGColorSpaceCreateDeviceRGB()
        let first = points.first!.pt, last = points.last!.pt

        // Şeridi kırpıp kuyruktan başa doğru saydamdan beyaza giden gradyanla doldurur
        func paint(_ scale: CGFloat, _ headAlpha: CGFloat) {
            ctx.saveGState()
            ctx.addPath(ribbon(scale))
            ctx.clip()
            let colors = [NSColor.white.withAlphaComponent(0).cgColor,
                          NSColor.white.withAlphaComponent(headAlpha).cgColor] as CFArray
            if let g = CGGradient(colorsSpace: space, colors: colors, locations: [0, 1]) {
                ctx.drawLinearGradient(g, start: first, end: last,
                                       options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
            }
            ctx.restoreGState()
        }

        paint(1 + glowBlur / 5, 0.07)   // dış parıltı
        paint(1 + glowBlur / 10, 0.12)  // iç parıltı
        paint(1.0, 0.95)                // parlak çekirdek
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    var windows: [NSWindow] = []
    var views: [TrailView] = []
    var timer: Timer?
    var statusItem: NSStatusItem?

    func applicationDidFinishLaunching(_ n: Notification) {
        buildWindows()

        NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil, queue: .main) { [weak self] _ in self?.buildWindows() }

        // Menü çubuğu simgesi (kapatmak için)
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem?.button?.title = "✦"
        let menu = NSMenu()
        menu.addItem(withTitle: "Çıkış", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        statusItem?.menu = menu

        // Sürekli çalışan döngü (~120 fps)
        let t = Timer(timeInterval: 1.0 / 120.0, repeats: true) { [weak self] _ in self?.tick() }
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    func buildWindows() {
        windows.forEach { $0.orderOut(nil) }
        windows.removeAll(); views.removeAll()

        for screen in NSScreen.screens {
            let w = NSWindow(contentRect: screen.frame, styleMask: .borderless,
                             backing: .buffered, defer: false)
            w.isOpaque = false
            w.backgroundColor = .clear
            w.hasShadow = false
            w.level = .screenSaver
            w.ignoresMouseEvents = true
            w.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary, .ignoresCycle]

            let v = TrailView(frame: NSRect(origin: .zero, size: screen.frame.size))
            v.origin = screen.frame.origin
            w.contentView = v
            w.orderFrontRegardless()
            windows.append(w); views.append(v)
        }
    }

    func tick() {
        let now = CACurrentMediaTime()
        let loc = NSEvent.mouseLocation
        for v in views {
            let hadPoints = !v.points.isEmpty
            v.add(loc, now: now)
            v.prune(now: now)
            if hadPoints || !v.points.isEmpty { v.needsDisplay = true }
        }
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)   // Dock'ta görünmez
let delegate = AppDelegate()
app.delegate = delegate
app.run()
