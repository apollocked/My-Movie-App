import Flutter
import UIKit

/// Root view controller (see Main.storyboard) that plays the animated splash while Flutter loads.
/// Flutter fades the splash out as soon as its first frame is ready, even mid-animation.
class SplashViewController: FlutterViewController {
    override func loadView() {
        splashScreenView = CrystalSplash()
        super.loadView()
    }
}

/// iPhone version of android/app/src/main/res/drawable/splash_crystal.xml: change both together.
/// It starts from the plain background of LaunchScreen.storyboard, so the switch cannot be seen.
private final class CrystalSplash: UIView {
    /// The logo's 1090-unit circle is 192 points wide, the size Android 12+ gives a splash icon.
    private static let canvas = CGRect(x: 0, y: 0, width: 192, height: 192)
    private static let toCanvas = CGAffineTransform(scaleX: 192 / 1090, y: 192 / 1090).translatedBy(x: 62, y: 61)
    private static let background = color(0xFF07090F)

    private let logo = CrystalSplash.group()
    private let glow = CrystalSplash.image(Logo.glow), disc = CrystalSplash.image(Logo.disc)
    private let ring = CrystalSplash.group()
    private let ringHalo = CrystalSplash.image(Logo.ringHalo), ringOut = CrystalSplash.image(Logo.ringOut), ringIn = CrystalSplash.image(Logo.ringIn)
    private let ribbon = CrystalSplash.group()
    private let ribbonHalo = CrystalSplash.image(Logo.ribHalo)
    private let loopCover = CrystalSplash.cover(along: Logo.loopRun), barCover = CrystalSplash.cover(along: Logo.barRun)
    private let play = CrystalSplash.group(pivot: CGPoint(x: 519, y: 491))
    private let playHalo = CrystalSplash.image(Logo.playHalo), playEdge = CrystalSplash.image(Logo.pEdge)
    private let left = CrystalSplash.image(Logo.pL), bottom = CrystalSplash.image(Logo.pB), top = CrystalSplash.image(Logo.pT)

    init() {
        super.init(frame: .zero)
        layer.backgroundColor = Self.background
        [ringHalo, ringOut, ringIn].forEach(ring.addSublayer)
        [
            ribbonHalo,
            Self.image(Logo.loop), Self.clip(loopCover, to: Logo.ribbon),
            Self.image(Logo.bar), Self.clip(barCover, to: Logo.barOutline),
        ].forEach(ribbon.addSublayer)
        [playHalo, left, bottom, top, playEdge].forEach(play.addSublayer)
        [glow, disc, ring, ribbon, play].forEach(logo.addSublayer)
        layer.addSublayer(logo)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        logo.position = CGPoint(x: bounds.midX, y: bounds.midY)
        CATransaction.commit()
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        // The layers already hold the finished logo, which is what Reduce Motion shows.
        if window != nil && !UIAccessibility.isReduceMotionEnabled { animate() }
    }

    // MARK: Animation

    private struct Track {
        let key: String
        let from: CGFloat, to: CGFloat
        /// Milliseconds, as in the Android file.
        let start: Double, length: Double
        let curve: CAMediaTimingFunction
    }

    private func animate() {
        let out = CAMediaTimingFunction(controlPoints: 0.16, 1, 0.3, 1)
        let soft = CAMediaTimingFunction(controlPoints: 0.35, 0, 0.15, 1)
        let linear = CAMediaTimingFunction(name: .linear)
        let unit = Self.toCanvas.a

        func run(_ layer: CALayer, _ tracks: Track...) {
            let group = CAAnimationGroup()
            group.duration = 0.74
            group.animations = tracks.map { track in
                let animation = CABasicAnimation(keyPath: track.key)
                animation.fromValue = track.from
                animation.toValue = track.to
                animation.beginTime = track.start / 1000
                animation.duration = track.length / 1000
                animation.timingFunction = track.curve
                animation.fillMode = .backwards
                return animation
            }
            layer.add(group, forKey: nil)
        }
        func fade(_ start: Double, _ length: Double, _ curve: CAMediaTimingFunction) -> Track {
            Track(key: "opacity", from: 0, to: 1, start: start, length: length, curve: curve)
        }
        func move(_ axis: String, _ from: CGFloat, _ start: Double, _ length: Double) -> Track {
            Track(key: "transform.translation.\(axis)", from: from * unit, to: 0, start: start, length: length, curve: out)
        }
        func uncover(_ start: Double, _ length: Double) -> Track {
            Track(key: "strokeStart", from: 0, to: 1, start: start, length: length, curve: soft)
        }

        run(top, fade(0, 90, linear), move("x", 90, 0, 280), move("y", -150, 0, 280))
        run(left, fade(30, 90, linear), move("x", -170, 30, 270))
        run(bottom, fade(60, 90, linear), move("x", 70, 60, 260), move("y", 170, 60, 260))
        run(play, Track(key: "transform.scale", from: 1.35, to: 1, start: 0, length: 330, curve: out))
        run(playEdge, fade(230, 60, linear))
        run(playHalo, fade(230, 120, soft))
        run(glow, fade(230, 170, out))
        run(disc, fade(240, 240, soft))
        run(ribbon, fade(240, 1, linear))
        run(loopCover, uncover(250, 370))
        run(barCover, uncover(330, 280))
        run(ribbonHalo, fade(480, 240, soft))
        run(ring, Track(key: "transform.scale", from: 0.76, to: 1, start: 360, length: 380, curve: out))
        run(
            ringOut, fade(360, 160, linear),
            Track(key: "transform.rotation.z", from: -.pi / 3, to: 0, start: 360, length: 380, curve: out))
        run(ringIn, fade(360, 160, linear))
        run(ringHalo, fade(500, 240, soft))
    }

    // MARK: Layers

    /// An empty layer that scales around `pivot` (logo units, the centre by default).
    private static func group(pivot: CGPoint = CGPoint(x: 483, y: 484)) -> CALayer {
        let layer = CALayer()
        layer.anchorPoint = CGPoint(x: (pivot.x + 62) / 1090, y: (pivot.y + 61) / 1090)
        layer.frame = canvas
        return layer
    }

    private static func image(_ shapes: [Shape]) -> CALayer {
        let layer = group()
        layer.contentsScale = UIScreen.main.scale
        layer.contents = UIGraphicsImageRenderer(size: canvas.size).image { renderer in
            renderer.cgContext.concatenate(toCanvas)
            shapes.forEach { $0.draw(renderer.cgContext) }
        }.cgImage
        return layer
    }

    /// A background-coloured stroke that hides the ribbon until it is trimmed away along `run`.
    private static func cover(along run: String) -> CAShapeLayer {
        let layer = shapeLayer(run)
        layer.fillColor = nil
        layer.strokeColor = background
        layer.lineWidth = 180 * toCanvas.a
        layer.strokeStart = 1
        return layer
    }

    private static func clip(_ layer: CALayer, to outline: String) -> CALayer {
        let holder = group()
        holder.addSublayer(layer)
        holder.mask = shapeLayer(outline)
        return holder
    }

    private static func shapeLayer(_ path: String) -> CAShapeLayer {
        var transform = toCanvas
        let layer = CAShapeLayer()
        layer.contentsScale = UIScreen.main.scale
        layer.path = Shape.path(path).copy(using: &transform)
        return layer
    }
}

private func color(_ argb: UInt32) -> CGColor {
    UIColor(
        red: CGFloat((argb >> 16) & 0xFF) / 255, green: CGFloat((argb >> 8) & 0xFF) / 255,
        blue: CGFloat(argb & 0xFF) / 255, alpha: CGFloat(argb >> 24) / 255
    ).cgColor
}

private struct Shape {
    typealias Stops = [(CGFloat, UInt32)]
    let draw: (CGContext) -> Void

    static func fill(_ path: String, _ from: (CGFloat, CGFloat), _ to: (CGFloat, CGFloat), _ stops: Stops) -> Shape {
        Shape { context in
            context.saveGState()
            context.addPath(Shape.path(path))
            context.clip()
            context.drawLinearGradient(
                gradient(stops), start: CGPoint(x: from.0, y: from.1), end: CGPoint(x: to.0, y: to.1),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
            context.restoreGState()
        }
    }

    static func circle(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat, _ stops: Stops) -> Shape {
        Shape { context in
            let center = CGPoint(x: x, y: y)
            context.drawRadialGradient(
                gradient(stops), startCenter: center, startRadius: 0, endCenter: center, endRadius: radius, options: [])
        }
    }

    static func line(_ path: String, _ argb: UInt32, _ width: CGFloat) -> Shape {
        Shape { context in
            context.setStrokeColor(color(argb))
            context.setLineWidth(width)
            context.setLineCap(.round)
            context.setLineJoin(.round)
            context.addPath(Shape.path(path))
            context.strokePath()
        }
    }

    /// Reads path data made only of absolute M, L, C and Z commands.
    static func path(_ data: String) -> CGPath {
        let path = CGMutablePath()
        let scanner = Scanner(string: data)
        func point() -> CGPoint {
            let x = scanner.scanDouble() ?? 0
            let y = scanner.scanDouble() ?? 0
            return CGPoint(x: x, y: y)
        }
        while let command = scanner.scanCharacter() {
            switch command {
            case "M": path.move(to: point())
            case "L": path.addLine(to: point())
            case "C":
                let control1 = point()
                let control2 = point()
                path.addCurve(to: point(), control1: control1, control2: control2)
            default: path.closeSubpath()
            }
        }
        return path
    }

    private static func gradient(_ stops: Stops) -> CGGradient {
        CGGradient(
            colorsSpace: CGColorSpace(name: CGColorSpace.sRGB), colors: stops.map { color($0.1) } as CFArray,
            locations: stops.map { $0.0 })!
    }
}

/// Shapes in the logo's own 960 x 960 space.
private enum Logo {
    static let ribbon = "M24 347C38 255 95 172 205 164L640 117C700 108 745 85 769 52C776 125 745 196 650 207L607 212L865 368C908 395 932 440 932 495C932 545 910 590 865 615L400 909C372 925 345 932 315 932C245 932 190 870 184 790C183 760 184 730 193 690L236 330C239 300 246 268 272 243L180 252C110 258 62 290 24 347ZM322 330L281 700C279 730 277 750 277 770C277 805 297 830 330 830C365 830 385 812 410 797L800 562C822 548 835 525 835 495C835 470 825 445 800 425L510 245C490 233 470 227 440 227C380 227 335 270 322 330Z"
    static let barOutline = "M24 347C60 262 112 219 170 212L358 192C318 222 292 262 285 312L236 330C239 300 246 268 272 243L180 252C110 258 62 290 24 347ZM769 52C745 118 705 152 640 160L470 180C405 192 352 232 330 296C352 250 392 227 440 227C470 227 490 233 510 245L540 226L607 212L650 207C745 196 776 125 769 52ZM24 347C38 255 95 172 205 164L640 117C700 108 745 85 769 52C745 118 705 152 640 160L470 180L358 192L170 212C112 219 60 262 24 347Z"
    static let loopRun = "M620 200C520 205 440 195 380 230C310 270 300 300 295 350L235 740C225 830 270 890 330 885C360 880 380 868 420 846L820 595C900 545 910 450 830 400L560 225"
    static let barRun = "M10 380C60 250 110 210 200 206L640 160C710 150 760 110 790 30"
    static let glow: [Shape] = [
        .circle(483, 484, 540, [(0, 0x80FF1F3D), (0.45, 0x52E00F30), (0.75, 0x1FA00020), (1, 0x00600014)]),
    ]
    static let disc: [Shape] = [
        .circle(483, 484, 470, [(0, 0xE62A0A1C), (0.6, 0xE633081A), (0.92, 0xE65A0A1E), (1, 0x005A0A1E)]),
    ]
    static let ringHalo: [Shape] = [
        .line("M202 129C285 47 382 15 480 15C556 15 626 35 691 73L640 88C590 66 536 55 480 55C402 55 332 78 270 121ZM789 150C843 206 884 274 903 353L852 320C836 269 808 223 769 184ZM887 645C832 820 688 954 512 954C475 954 438 951 403 944L452 914C622 922 768 828 833 679ZM111 307C90 320 68 337 53 358C41 398 36 440 36 484C36 600 78 705 148 785L154 727C102 657 74 572 74 484C74 420 86 360 111 307Z", 0x0BFF1F3D, 44),
        .line("M202 129C285 47 382 15 480 15C556 15 626 35 691 73L640 88C590 66 536 55 480 55C402 55 332 78 270 121ZM789 150C843 206 884 274 903 353L852 320C836 269 808 223 769 184ZM887 645C832 820 688 954 512 954C475 954 438 951 403 944L452 914C622 922 768 828 833 679ZM111 307C90 320 68 337 53 358C41 398 36 440 36 484C36 600 78 705 148 785L154 727C102 657 74 572 74 484C74 420 86 360 111 307Z", 0x0EFF1F3D, 32),
        .line("M202 129C285 47 382 15 480 15C556 15 626 35 691 73L640 88C590 66 536 55 480 55C402 55 332 78 270 121ZM789 150C843 206 884 274 903 353L852 320C836 269 808 223 769 184ZM887 645C832 820 688 954 512 954C475 954 438 951 403 944L452 914C622 922 768 828 833 679ZM111 307C90 320 68 337 53 358C41 398 36 440 36 484C36 600 78 705 148 785L154 727C102 657 74 572 74 484C74 420 86 360 111 307Z", 0x13FF1F3D, 21),
        .line("M202 129C285 47 382 15 480 15C556 15 626 35 691 73L640 88C590 66 536 55 480 55C402 55 332 78 270 121ZM789 150C843 206 884 274 903 353L852 320C836 269 808 223 769 184ZM887 645C832 820 688 954 512 954C475 954 438 951 403 944L452 914C622 922 768 828 833 679ZM111 307C90 320 68 337 53 358C41 398 36 440 36 484C36 600 78 705 148 785L154 727C102 657 74 572 74 484C74 420 86 360 111 307Z", 0x1AFF1F3D, 12),
        .line("M202 129C285 47 382 15 480 15C556 15 626 35 691 73L640 88C590 66 536 55 480 55C402 55 332 78 270 121ZM789 150C843 206 884 274 903 353L852 320C836 269 808 223 769 184ZM887 645C832 820 688 954 512 954C475 954 438 951 403 944L452 914C622 922 768 828 833 679ZM111 307C90 320 68 337 53 358C41 398 36 440 36 484C36 600 78 705 148 785L154 727C102 657 74 572 74 484C74 420 86 360 111 307Z", 0x24FF1F3D, 5),
    ]
    static let ringOut: [Shape] = [
        .fill("M202 129C285 47 382 15 480 15C556 15 626 35 691 73L640 88C590 66 536 55 480 55C402 55 332 78 270 121Z", (202, 129), (691, 60), [(0, 0xFFFF3F50), (0.45, 0xFFFF7C86), (1, 0xFFFFB4B8)]),
        .fill("M789 150C843 206 884 274 903 353L852 320C836 269 808 223 769 184Z", (780, 150), (890, 350), [(0, 0xFFFF8790), (1, 0xFFFF3247)]),
        .fill("M887 645C832 820 688 954 512 954C475 954 438 951 403 944L452 914C622 922 768 828 833 679Z", (880, 650), (410, 940), [(0, 0xFFFF6570), (0.4, 0xFFE01934), (0.8, 0xFFC40D2B), (1, 0xFFF0263F)]),
        .fill("M111 307C90 320 68 337 53 358C41 398 36 440 36 484C36 600 78 705 148 785L154 727C102 657 74 572 74 484C74 420 86 360 111 307Z", (90, 310), (140, 780), [(0, 0xFFFF4555), (0.45, 0xFFFF5663), (1, 0xFFD01030)]),
        .line("M202 129C285 47 382 15 480 15C556 15 626 35 691 73M789 150C843 206 884 274 903 353M36 484C36 440 41 398 53 358", 0xA6FFD9DB, 2.5),
        .line("M833 679C768 828 622 922 452 914", 0x99FF8A93, 2),
    ]
    static let ringIn: [Shape] = [
        .fill("M173 290L147 294C116 350 101 415 101 480C101 553 122 623 160 682L164 652C135 600 121 542 121 480C121 412 139 347 173 290Z", (150, 290), (160, 680), [(0, 0xFFFF4152), (1, 0xFFD8142F)]),
        .fill("M752 200C778 228 798 260 811 294L781 275C769 251 754 229 735 210Z", (150, 290), (160, 680), [(0, 0xFFFF4152), (1, 0xFFD8142F)]),
        .fill("M788 706C725 815 620 880 498 886L530 868C620 850 700 800 750 729Z", (788, 706), (498, 886), [(0, 0xFFFF4152), (1, 0xFFB50B29)]),
    ]
    static let ribHalo: [Shape] = [
        .line("M24 347C38 255 95 172 205 164L640 117C700 108 745 85 769 52C776 125 745 196 650 207L607 212L865 368C908 395 932 440 932 495C932 545 910 590 865 615L400 909C372 925 345 932 315 932C245 932 190 870 184 790C183 760 184 730 193 690L236 330C239 300 246 268 272 243L180 252C110 258 62 290 24 347ZM322 330L281 700C279 730 277 750 277 770C277 805 297 830 330 830C365 830 385 812 410 797L800 562C822 548 835 525 835 495C835 470 825 445 800 425L510 245C490 233 470 227 440 227C380 227 335 270 322 330Z", 0x0BFF1F3D, 44),
        .line("M24 347C38 255 95 172 205 164L640 117C700 108 745 85 769 52C776 125 745 196 650 207L607 212L865 368C908 395 932 440 932 495C932 545 910 590 865 615L400 909C372 925 345 932 315 932C245 932 190 870 184 790C183 760 184 730 193 690L236 330C239 300 246 268 272 243L180 252C110 258 62 290 24 347ZM322 330L281 700C279 730 277 750 277 770C277 805 297 830 330 830C365 830 385 812 410 797L800 562C822 548 835 525 835 495C835 470 825 445 800 425L510 245C490 233 470 227 440 227C380 227 335 270 322 330Z", 0x0EFF1F3D, 32),
        .line("M24 347C38 255 95 172 205 164L640 117C700 108 745 85 769 52C776 125 745 196 650 207L607 212L865 368C908 395 932 440 932 495C932 545 910 590 865 615L400 909C372 925 345 932 315 932C245 932 190 870 184 790C183 760 184 730 193 690L236 330C239 300 246 268 272 243L180 252C110 258 62 290 24 347ZM322 330L281 700C279 730 277 750 277 770C277 805 297 830 330 830C365 830 385 812 410 797L800 562C822 548 835 525 835 495C835 470 825 445 800 425L510 245C490 233 470 227 440 227C380 227 335 270 322 330Z", 0x13FF1F3D, 21),
        .line("M24 347C38 255 95 172 205 164L640 117C700 108 745 85 769 52C776 125 745 196 650 207L607 212L865 368C908 395 932 440 932 495C932 545 910 590 865 615L400 909C372 925 345 932 315 932C245 932 190 870 184 790C183 760 184 730 193 690L236 330C239 300 246 268 272 243L180 252C110 258 62 290 24 347ZM322 330L281 700C279 730 277 750 277 770C277 805 297 830 330 830C365 830 385 812 410 797L800 562C822 548 835 525 835 495C835 470 825 445 800 425L510 245C490 233 470 227 440 227C380 227 335 270 322 330Z", 0x1AFF1F3D, 12),
        .line("M24 347C38 255 95 172 205 164L640 117C700 108 745 85 769 52C776 125 745 196 650 207L607 212L865 368C908 395 932 440 932 495C932 545 910 590 865 615L400 909C372 925 345 932 315 932C245 932 190 870 184 790C183 760 184 730 193 690L236 330C239 300 246 268 272 243L180 252C110 258 62 290 24 347ZM322 330L281 700C279 730 277 750 277 770C277 805 297 830 330 830C365 830 385 812 410 797L800 562C822 548 835 525 835 495C835 470 825 445 800 425L510 245C490 233 470 227 440 227C380 227 335 270 322 330Z", 0x24FF1F3D, 5),
    ]
    static let loop: [Shape] = [
        .fill("M193 730C197 800 240 850 295 850C335 850 370 832 420 806L770 606L845 560C842 610 806 650 762 677L400 909C372 925 345 932 315 932C245 932 190 870 184 790C183 765 186 745 193 730Z", (820, 600), (300, 900), [(0, 0xFFE01631), (0.35, 0xFFA30220), (0.75, 0xFFB00624), (1, 0xFFD41432)]),
        .fill("M800 425C840 452 858 490 858 535C858 590 820 640 762 677C806 636 834 580 835 495C835 470 825 445 800 425Z", (845, 450), (700, 700), [(0, 0xFF7A0016), (0.5, 0xFFB00523), (1, 0xFFD81430)]),
        .fill("M835 508C835 530 822 548 800 562L410 797C385 812 365 830 330 830C352 838 380 832 420 812L770 606C815 580 836 550 835 508Z", (835, 520), (340, 830), [(0, 0xFFFF4152), (0.35, 0xFFE01631), (1, 0xFFA80423)]),
        .fill("M607 212L675 253L593 249L510 245C498 237 486 231 470 228L540 217Z", (540, 215), (660, 250), [(0, 0xFF9C001C), (1, 0xFFE21B35)]),
        .fill("M510 245L593 249L675 253L865 368C908 395 932 440 932 495C932 545 910 590 865 615L762 677C820 640 858 590 858 535C858 490 840 452 800 425Z", (540, 250), (860, 640), [(0, 0xFFFF2F44), (0.5, 0xFFFF3B4C), (0.8, 0xFFFF4A59), (1, 0xFFFF5A67)]),
        .fill("M593 249L675 253L865 368C908 395 932 440 932 495C932 536 916 575 888 600C902 562 902 520 890 482C880 446 862 416 832 396Z", (620, 250), (920, 580), [(0, 0xFFFF5F6B), (0.5, 0xFFFF7A84), (1, 0xFFFF4D5C)]),
        .fill("M358 192C302 238 287 285 283 330L233 745C231 790 238 822 262 846C222 828 197 785 193 730L193 690L236 330C239 300 246 268 272 243L240 205Z", (260, 250), (210, 820), [(0, 0xFFFF3347), (0.55, 0xFFF52A40), (1, 0xFFC50B2A)]),
        .fill("M358 192L470 180C385 197 333 250 322 330L281 700C279 730 277 750 277 770C277 800 290 822 312 828C300 846 280 850 262 846C238 822 231 790 233 745L283 330C287 285 302 238 358 192Z", (400, 190), (255, 800), [(0, 0xFFFF9DA3), (0.28, 0xFFFF808A), (0.62, 0xFFF02C43), (1, 0xFFA90322)]),
        .fill("M193 722C192 806 238 856 296 856C334 856 368 840 402 820C366 836 332 846 298 845C244 843 203 800 193 722Z", (193, 722), (402, 820), [(0, 0xFFFFD0D3), (0.5, 0xFFFF9AA1), (1, 0x00FF4D5C)]),
        .line("M675 253L865 368C908 395 932 440 932 495C932 545 910 590 865 615", 0xBFFFD0D3, 2.6),
        .line("M865 615L400 909C372 925 345 932 315 932C245 932 190 870 184 790", 0xCCFF6A76, 2.6),
        .line("M470 180C385 197 333 250 322 330L281 700", 0xB3FFE3E4, 2.4),
        .line("M510 245L800 425C840 452 858 490 858 535", 0xBFFF97A0, 2.4),
        .line("M835 495C835 525 822 548 800 562L410 797", 0xBFFF7E89, 2.4),
        .line("M193 690L236 330C239 300 246 268 272 243", 0xB3FF808A, 2),
    ]
    static let bar: [Shape] = [
        .fill("M24 347C60 262 112 219 170 212L358 192C318 222 292 262 285 312L236 330C239 300 246 268 272 243L180 252C110 258 62 290 24 347Z", (40, 330), (330, 200), [(0, 0xFFE8122F), (0.5, 0xFFFF2B40), (1, 0xFFFF3448)]),
        .fill("M769 52C745 118 705 152 640 160L470 180C405 192 352 232 330 296C352 250 392 227 440 227C470 227 490 233 510 245L540 226L607 212L650 207C745 196 776 125 769 52Z", (700, 90), (600, 240), [(0, 0xFFFF3B4C), (0.55, 0xFFFF1F38), (1, 0xFFC90727)]),
        .fill("M24 347C38 255 95 172 205 164L640 117C700 108 745 85 769 52C745 118 705 152 640 160L470 180L358 192L170 212C112 219 60 262 24 347Z", (24, 330), (769, 60), [(0, 0xFFFF3045), (0.3, 0xFFFF5461), (0.62, 0xFFFF8A92), (1, 0xFFFFD9DB)]),
        .line("M24 347C38 255 95 172 205 164L640 117C700 108 745 85 769 52", 0xCCFFE3E4, 2.6),
        .line("M640 160L470 180", 0xB3FFE3E4, 2.4),
        .line("M272 243L180 252C110 258 62 290 24 347", 0xB3FF808A, 2),
    ]
    static let playHalo: [Shape] = [
        .line("M409 293L740 490L409 692C405 560 405 425 409 293Z", 0x0BFF1F3D, 44),
        .line("M409 293L740 490L409 692C405 560 405 425 409 293Z", 0x0EFF1F3D, 32),
        .line("M409 293L740 490L409 692C405 560 405 425 409 293Z", 0x13FF1F3D, 21),
        .line("M409 293L740 490L409 692C405 560 405 425 409 293Z", 0x1AFF1F3D, 12),
        .line("M409 293L740 490L409 692C405 560 405 425 409 293Z", 0x24FF1F3D, 5),
    ]
    static let pL: [Shape] = [
        .fill("M409 293L510 491L409 692C405 560 405 425 409 293Z", (409, 300), (440, 680), [(0, 0xFFFF4757), (1, 0xFFF71C35)]),
    ]
    static let pB: [Shape] = [
        .fill("M510 491L740 490L409 692Z", (520, 500), (600, 600), [(0, 0xFFB30423), (0.6, 0xFFE01230), (1, 0xFFFF3A4C)]),
    ]
    static let pT: [Shape] = [
        .fill("M409 293L740 490L510 491Z", (409, 300), (640, 520), [(0, 0xFFFFD3D5), (0.45, 0xFFFF9EA4), (1, 0xFFFF5A68)]),
    ]
    static let pEdge: [Shape] = [
        .line("M409 293L740 490", 0xE6FFF0F0, 3),
        .line("M409 293L510 491L740 490", 0xCCFFC4C8, 2.2),
        .line("M740 490L409 692", 0xCCFF6F7B, 3),
        .line("M510 491L409 692", 0xB3FF5463, 1.6),
    ]
}
