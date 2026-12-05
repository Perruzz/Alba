import SwiftUI

/// Generatore deterministico leggero per evitare allocazioni o randomness instabile per-frame in Canvas.
private struct SeededLCG {
    private var state: UInt64

    init(seed: UInt64) {
        self.state = seed == 0 ? 1 : seed
    }

    mutating func nextDouble() -> Double {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        let shifted = Double((state >> 16) & 0xFFFF_FFFF)
        return shifted / Double(0xFFFF_FFFF)
    }

    mutating func nextRange(_ min: Double, _ max: Double) -> Double {
        min + (max - min) * nextDouble()
    }
}

struct WellnessTreeCanvas: View {
    let stage: TreeStage
    let isInAutumnalRest: Bool
    var burstToken: Int = 0
    var interactive: Bool = true
    var onTapTree: (() -> Void)? = nil

    @State private var lastBurstDate: Date = .distantPast
    @State private var tapPulse: Bool = false

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            let now = timeline.date
            let time = now.timeIntervalSinceReferenceDate
            let burstElapsed = now.timeIntervalSince(lastBurstDate)
            let burstActive = burstElapsed >= 0 && burstElapsed < 1.6

            Canvas { context, size in
                drawScene(
                    context: &context,
                    size: size,
                    time: time,
                    burstProgress: burstActive ? burstElapsed / 1.6 : nil
                )
            }
        }
        .scaleEffect(tapPulse ? 1.02 : 1.0)
        .animation(AlbaMotion.bloom, value: tapPulse)
        .contentShape(Rectangle())
        .onTapGesture {
            guard interactive else { return }
            lastBurstDate = Date()
            tapPulse = true
            HapticService.shared.playTreeGrowth()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                tapPulse = false
            }
            onTapTree?()
        }
        .onChange(of: burstToken) { _, _ in
            lastBurstDate = Date()
            tapPulse = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                tapPulse = false
            }
        }
        .accessibilityLabel("Albero del Benessere, stadio \(stage.title)")
    }

    // MARK: - Disegno Scena Completa

    private func drawScene(
        context: inout GraphicsContext,
        size: CGSize,
        time: TimeInterval,
        burstProgress: Double?
    ) {
        let w = size.width
        let h = size.height
        let groundY = h * 0.84
        let centerX = w * 0.5
        let sway = sin(time * 1.15) * 5.0 + cos(time * 0.55) * 2.5

        // 1. Alone alba caldo dietro la chioma
        let haloCenter = CGPoint(x: centerX, y: h * (stage.index <= 1 ? 0.62 : 0.45))
        let haloRadius = min(w, h) * 0.46
        let haloGradient = Gradient(colors: [
            (isInAutumnalRest ? AlbaTheme.accentWarm : AlbaTheme.sunriseGlow).opacity(0.36),
            AlbaTheme.surfaceSecondary.opacity(0.16),
            Color.clear
        ])
        context.fill(
            Path(ellipseIn: CGRect(
                x: haloCenter.x - haloRadius,
                y: haloCenter.y - haloRadius,
                width: haloRadius * 2,
                height: haloRadius * 2
            )),
            with: .radialGradient(haloGradient, center: haloCenter, startRadius: 6, endRadius: haloRadius)
        )

        // 2. Collinetta di terra morbida
        var hill = Path()
        hill.move(to: CGPoint(x: -10, y: h + 10))
        hill.addLine(to: CGPoint(x: -10, y: groundY + 14))
        hill.addQuadCurve(
            to: CGPoint(x: w + 10, y: groundY + 14),
            control: CGPoint(x: centerX, y: groundY - 24)
        )
        hill.addLine(to: CGPoint(x: w + 10, y: h + 10))
        hill.closeSubpath()

        let hillColor = isInAutumnalRest
            ? AlbaTheme.accentSecondary.opacity(0.30)
            : AlbaTheme.accentPrimary.opacity(0.24)
        context.fill(hill, with: .color(hillColor))

        // Ombra morbida sotto il tronco / seme
        let shadowWidth = min(w * 0.34, 48.0 + Double(stage.index) * 16.0)
        context.fill(
            Path(ellipseIn: CGRect(x: centerX - shadowWidth / 2, y: groundY - 4, width: shadowWidth, height: 10)),
            with: .color(AlbaTheme.trunkWood.opacity(0.14))
        )

        // 3. Albero in base allo stadio
        let basePoint = CGPoint(x: centerX, y: groundY + 1)
        switch stage {
        case .seme:
            drawSeedStage(context: &context, base: basePoint, time: time)
        case .germoglio:
            drawSproutStage(context: &context, base: basePoint, sway: sway * 0.45, size: size)
        case .piantina:
            drawSaplingStage(context: &context, base: basePoint, sway: sway * 0.7, size: size)
        case .giovaneAlbero, .chiomaRigogliosa, .fioritura, .alberoConFrutti:
            drawFullTreeStage(
                context: &context,
                stage: stage,
                base: basePoint,
                sway: sway,
                size: size,
                time: time
            )
        }

        // 4. Particelle di linfa ascendenti
        drawSapParticles(context: &context, size: size, groundY: groundY, time: time)

        // 5. Foglie in discesa dolce durante il riposo autunnale
        if isInAutumnalRest && stage.index >= 2 {
            drawAutumnFallingLeaves(context: &context, size: size, groundY: groundY, time: time)
        }

        // 6. Burst dorato su tocco / crescita
        if let progress = burstProgress {
            drawGrowthBurst(context: &context, center: CGPoint(x: centerX, y: groundY - h * 0.32), progress: progress, maxRadius: min(w, h) * 0.40)
        }
    }

    // MARK: - Stadio 0: Seme

    private func drawSeedStage(context: inout GraphicsContext, base: CGPoint, time: TimeInterval) {
        let pulse = 1.0 + sin(time * 2.2) * 0.04
        let w = 26.0 * pulse
        let h = 34.0 * pulse

        var seed = Path()
        seed.move(to: CGPoint(x: base.x, y: base.y - h))
        seed.addCurve(
            to: CGPoint(x: base.x, y: base.y),
            control1: CGPoint(x: base.x + w, y: base.y - h * 0.55),
            control2: CGPoint(x: base.x + w * 0.75, y: base.y)
        )
        seed.addCurve(
            to: CGPoint(x: base.x, y: base.y - h),
            control1: CGPoint(x: base.x - w * 0.75, y: base.y),
            control2: CGPoint(x: base.x - w, y: base.y - h * 0.55)
        )
        context.fill(seed, with: .color(AlbaTheme.accentSecondary))

        // Piccola gemma verde che fa capolino
        var tip = Path()
        tip.move(to: CGPoint(x: base.x, y: base.y - h + 2))
        tip.addQuadCurve(
            to: CGPoint(x: base.x + 8, y: base.y - h - 12),
            control: CGPoint(x: base.x + 1, y: base.y - h - 8)
        )
        tip.addQuadCurve(
            to: CGPoint(x: base.x, y: base.y - h + 2),
            control: CGPoint(x: base.x + 10, y: base.y - h - 3)
        )
        context.fill(tip, with: .color(AlbaTheme.accentPrimary))
    }

    // MARK: - Stadio 1: Germoglio

    private func drawSproutStage(context: inout GraphicsContext, base: CGPoint, sway: Double, size: CGSize) {
        let height = size.height * 0.24
        let top = CGPoint(x: base.x + sway, y: base.y - height)

        var stem = Path()
        stem.move(to: base)
        stem.addQuadCurve(to: top, control: CGPoint(x: base.x + sway * 0.3, y: base.y - height * 0.5))
        context.stroke(stem, with: .color(AlbaTheme.accentPrimaryDeep), style: StrokeStyle(lineWidth: 5, lineCap: .round))

        drawLeaf(context: &context, origin: top, angle: -0.65 + sway * 0.012, length: 24, width: 13, color: leafPrimaryColor)
        drawLeaf(context: &context, origin: top, angle: 0.72 + sway * 0.012, length: 22, width: 12, color: leafSecondaryColor)
    }

    // MARK: - Stadio 2: Piantina

    private func drawSaplingStage(context: inout GraphicsContext, base: CGPoint, sway: Double, size: CGSize) {
        let height = size.height * 0.38
        let top = CGPoint(x: base.x + sway, y: base.y - height)

        var stem = Path()
        stem.move(to: CGPoint(x: base.x - 4, y: base.y))
        stem.addQuadCurve(to: CGPoint(x: top.x - 1.5, y: top.y), control: CGPoint(x: base.x - 2 + sway * 0.4, y: base.y - height * 0.5))
        stem.addLine(to: CGPoint(x: top.x + 1.5, y: top.y))
        stem.addQuadCurve(to: CGPoint(x: base.x + 4, y: base.y), control: CGPoint(x: base.x + 2 + sway * 0.4, y: base.y - height * 0.5))
        stem.closeSubpath()
        context.fill(stem, with: .color(AlbaTheme.trunkWood))

        // Due rami sottili
        let midL = CGPoint(x: base.x + sway * 0.55 - 26, y: base.y - height * 0.65)
        let midR = CGPoint(x: base.x + sway * 0.55 + 24, y: base.y - height * 0.58)
        drawBranch(context: &context, from: CGPoint(x: base.x + sway * 0.4, y: base.y - height * 0.48), to: midL, width: 3.5)
        drawBranch(context: &context, from: CGPoint(x: base.x + sway * 0.4, y: base.y - height * 0.42), to: midR, width: 3.5)

        drawLeaf(context: &context, origin: midL, angle: -0.9, length: 24, width: 13, color: leafSecondaryColor)
        drawLeaf(context: &context, origin: midR, angle: 0.85, length: 24, width: 13, color: leafPrimaryColor)
        drawLeaf(context: &context, origin: top, angle: -0.35, length: 26, width: 14, color: leafPrimaryColor)
        drawLeaf(context: &context, origin: top, angle: 0.45, length: 24, width: 13, color: leafSecondaryColor)
    }

    // MARK: - Stadi 3–6: Giovane Albero → Albero con Frutti

    private func drawFullTreeStage(
        context: inout GraphicsContext,
        stage: TreeStage,
        base: CGPoint,
        sway: Double,
        size: CGSize,
        time: TimeInterval
    ) {
        let factor: Double
        switch stage {
        case .giovaneAlbero: factor = 0.72
        case .chiomaRigogliosa: factor = 0.88
        case .fioritura: factor = 0.94
        case .alberoConFrutti: factor = 1.0
        default: factor = 0.8
        }

        let trunkHeight = size.height * 0.34 * factor
        let trunkBaseHalf = 10.0 * factor
        let trunkTopHalf = 4.2 * factor
        let trunkTop = CGPoint(x: base.x + sway * 0.32, y: base.y - trunkHeight)

        // Tronco con curve morbide e radici
        var trunk = Path()
        trunk.move(to: CGPoint(x: base.x - trunkBaseHalf * 1.45, y: base.y + 1))
        trunk.addCurve(
            to: CGPoint(x: trunkTop.x - trunkTopHalf, y: trunkTop.y),
            control1: CGPoint(x: base.x - trunkBaseHalf * 0.7, y: base.y - trunkHeight * 0.25),
            control2: CGPoint(x: trunkTop.x - trunkTopHalf * 1.3, y: base.y - trunkHeight * 0.75)
        )
        trunk.addLine(to: CGPoint(x: trunkTop.x + trunkTopHalf, y: trunkTop.y))
        trunk.addCurve(
            to: CGPoint(x: base.x + trunkBaseHalf * 1.45, y: base.y + 1),
            control1: CGPoint(x: trunkTop.x + trunkTopHalf * 1.3, y: base.y - trunkHeight * 0.75),
            control2: CGPoint(x: base.x + trunkBaseHalf * 0.7, y: base.y - trunkHeight * 0.25)
        )
        trunk.closeSubpath()
        context.fill(trunk, with: .color(AlbaTheme.trunkWood))

        // Rami principali
        let leftTip = CGPoint(x: trunkTop.x - 48 * factor + sway * 0.65, y: trunkTop.y - 42 * factor)
        let rightTip = CGPoint(x: trunkTop.x + 48 * factor + sway * 0.65, y: trunkTop.y - 38 * factor)
        let centerTip = CGPoint(x: trunkTop.x + sway * 0.8, y: trunkTop.y - 62 * factor)

        let forkOrigin = CGPoint(x: trunkTop.x, y: trunkTop.y + 12)
        drawBranch(context: &context, from: forkOrigin, to: leftTip, width: 6.0 * factor)
        drawBranch(context: &context, from: forkOrigin, to: rightTip, width: 6.0 * factor)
        drawBranch(context: &context, from: trunkTop, to: centerTip, width: 5.0 * factor)

        // Chioma a strati organici
        let canopyCenter = CGPoint(x: trunkTop.x + sway * 0.85, y: trunkTop.y - 46 * factor)
        let rx = size.width * 0.25 * factor
        let ry = size.height * 0.17 * factor

        let clusters: [(CGPoint, CGFloat, CGFloat, Color)] = [
            (CGPoint(x: canopyCenter.x, y: canopyCenter.y + 4), rx * 0.92, ry * 0.86, leafDeepColor.opacity(0.88)),
            (CGPoint(x: canopyCenter.x - rx * 0.62, y: canopyCenter.y + 16), rx * 0.68, ry * 0.72, leafPrimaryColor.opacity(0.92)),
            (CGPoint(x: canopyCenter.x + rx * 0.62, y: canopyCenter.y + 14), rx * 0.68, ry * 0.72, leafPrimaryColor.opacity(0.92)),
            (CGPoint(x: canopyCenter.x, y: canopyCenter.y - ry * 0.42), rx * 0.75, ry * 0.74, leafSecondaryColor.opacity(0.94))
        ]

        for (pt, crx, cry, color) in clusters {
            context.fill(
                Path(ellipseIn: CGRect(x: pt.x - crx, y: pt.y - cry, width: crx * 2, height: cry * 2)),
                with: .color(color)
            )
        }

        // Foglie di dettaglio lungo i bordi della chioma
        var lcg = SeededLCG(seed: 42)
        let leafCount = stage == .giovaneAlbero ? 14 : 26
        for i in 0..<leafCount {
            let angle = lcg.nextRange(0, .pi * 2)
            let dist = lcg.nextRange(0.45, 1.02)
            let lx = canopyCenter.x + cos(angle) * rx * dist + sin(time * 1.4 + Double(i)) * 1.5
            let ly = canopyCenter.y + sin(angle) * ry * dist
            let leafColor = i % 2 == 0 ? leafSecondaryColor : leafPrimaryColor
            drawLeaf(
                context: &context,
                origin: CGPoint(x: lx, y: ly),
                angle: angle + .pi * 0.5,
                length: 14 * factor,
                width: 8 * factor,
                color: leafColor.opacity(0.85)
            )
        }

        // Stadio 5: Fioritura
        if stage == .fioritura || stage == .alberoConFrutti {
            var blossomGen = SeededLCG(seed: 108)
            let blossomCount = stage == .fioritura ? 14 : 8
            for i in 0..<blossomCount {
                let a = blossomGen.nextRange(0, .pi * 2)
                let d = blossomGen.nextRange(0.25, 0.85)
                let bx = canopyCenter.x + cos(a) * rx * d
                let by = canopyCenter.y + sin(a) * ry * d
                let scale = 0.88 + sin(time * 2.0 + Double(i)) * 0.12
                drawBlossom(context: &context, center: CGPoint(x: bx, y: by), radius: 5.5 * scale)
            }
        }

        // Stadio 6: Albero con Frutti
        if stage == .alberoConFrutti {
            var fruitGen = SeededLCG(seed: 2026)
            for i in 0..<9 {
                let a = fruitGen.nextRange(0.2, .pi * 1.8)
                let d = fruitGen.nextRange(0.28, 0.78)
                let fx = canopyCenter.x + cos(a) * rx * d
                let fy = canopyCenter.y + sin(a) * ry * d + 4
                let glow = 1.0 + sin(time * 1.8 + Double(i)) * 0.06
                drawFruit(context: &context, center: CGPoint(x: fx, y: fy), radius: 6.2 * glow)
            }
        }
    }

    // MARK: - Helper Vettoriali

    private func drawBranch(context: inout GraphicsContext, from: CGPoint, to: CGPoint, width: CGFloat) {
        var path = Path()
        path.move(to: from)
        let ctrl = CGPoint(x: (from.x + to.x) * 0.5, y: from.y - (from.y - to.y) * 0.25)
        path.addQuadCurve(to: to, control: ctrl)
        context.stroke(path, with: .color(AlbaTheme.trunkWood), style: StrokeStyle(lineWidth: width, lineCap: .round))
    }

    private func drawLeaf(
        context: inout GraphicsContext,
        origin: CGPoint,
        angle: Double,
        length: Double,
        width: Double,
        color: Color
    ) {
        let dx = cos(angle)
        let dy = sin(angle)
        let nx = -dy
        let ny = dx

        let tip = CGPoint(x: origin.x + dx * length, y: origin.y + dy * length)
        let c1 = CGPoint(x: origin.x + dx * length * 0.45 + nx * width, y: origin.y + dy * length * 0.45 + ny * width)
        let c2 = CGPoint(x: origin.x + dx * length * 0.45 - nx * width, y: origin.y + dy * length * 0.45 - ny * width)

        var path = Path()
        path.move(to: origin)
        path.addQuadCurve(to: tip, control: c1)
        path.addQuadCurve(to: origin, control: c2)
        context.fill(path, with: .color(color))
    }

    private func drawBlossom(context: inout GraphicsContext, center: CGPoint, radius: Double) {
        for p in 0..<5 {
            let angle = Double(p) * (.pi * 2 / 5)
            let px = center.x + cos(angle) * radius * 0.75
            let py = center.y + sin(angle) * radius * 0.75
            context.fill(
                Path(ellipseIn: CGRect(x: px - radius * 0.52, y: py - radius * 0.52, width: radius * 1.04, height: radius * 1.04)),
                with: .color(AlbaTheme.blossomCream)
            )
        }
        context.fill(
            Path(ellipseIn: CGRect(x: center.x - 2.3, y: center.y - 2.3, width: 4.6, height: 4.6)),
            with: .color(AlbaTheme.accentWarm)
        )
    }

    private func drawFruit(context: inout GraphicsContext, center: CGPoint, radius: Double) {
        context.fill(
            Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)),
            with: .color(AlbaTheme.accentWarm)
        )
        context.fill(
            Path(ellipseIn: CGRect(x: center.x - radius * 0.45, y: center.y - radius * 0.55, width: radius * 0.45, height: radius * 0.45)),
            with: .color(AlbaTheme.blossomCream.opacity(0.65))
        )
    }

    private func drawSapParticles(context: inout GraphicsContext, size: CGSize, groundY: CGFloat, time: TimeInterval) {
        var gen = SeededLCG(seed: 77)
        let count = 7 + stage.index * 2
        for i in 0..<count {
            let baseX = size.width * (0.28 + gen.nextDouble() * 0.44)
            let speed = 14.0 + gen.nextDouble() * 14.0
            let phase = gen.nextDouble() * 100.0
            let travel = (time * speed + phase).truncatingRemainder(dividingBy: Double(groundY * 0.72))
            let y = groundY - CGFloat(travel)
            let x = baseX + sin(time * 1.6 + Double(i)) * 7.0
            let progress = travel / Double(groundY * 0.72)
            let alpha = sin(progress * .pi) * 0.55
            let r = 2.0 + gen.nextDouble() * 2.2
            context.fill(
                Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)),
                with: .color(AlbaTheme.sunriseGlow.opacity(alpha))
            )
        }
    }

    private func drawAutumnFallingLeaves(context: inout GraphicsContext, size: CGSize, groundY: CGFloat, time: TimeInterval) {
        var gen = SeededLCG(seed: 909)
        for i in 0..<5 {
            let startX = size.width * (0.26 + gen.nextDouble() * 0.48)
            let span = groundY * 0.48
            let yOffset = (time * 18.0 + Double(i) * 32.0).truncatingRemainder(dividingBy: Double(span))
            let y = groundY * 0.34 + CGFloat(yOffset)
            let x = startX + sin(time * 1.8 + Double(i) * 1.7) * 14.0
            drawLeaf(
                context: &context,
                origin: CGPoint(x: x, y: y),
                angle: sin(time + Double(i)) * 0.8 + 0.4,
                length: 11,
                width: 6,
                color: (i % 2 == 0 ? AlbaTheme.accentWarm : AlbaTheme.statusWarning).opacity(0.75)
            )
        }
    }

    private func drawGrowthBurst(context: inout GraphicsContext, center: CGPoint, progress: Double, maxRadius: CGFloat) {
        let radius = maxRadius * progress
        let alpha = (1.0 - progress) * 0.65
        context.stroke(
            Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)),
            with: .color(AlbaTheme.sunriseGlow.opacity(alpha)),
            lineWidth: 2.5
        )
        for i in 0..<10 {
            let angle = Double(i) * (.pi * 2 / 10) + progress * 0.6
            let px = center.x + cos(angle) * radius * 0.85
            let py = center.y + sin(angle) * radius * 0.85
            context.fill(
                Path(ellipseIn: CGRect(x: px - 3, y: py - 3, width: 6, height: 6)),
                with: .color(AlbaTheme.accentWarm.opacity(alpha))
            )
        }
    }

    // MARK: - Colori Dinamici Chioma

    private var leafPrimaryColor: Color {
        isInAutumnalRest ? AlbaTheme.statusWarning : AlbaTheme.accentPrimary
    }

    private var leafSecondaryColor: Color {
        isInAutumnalRest ? AlbaTheme.accentWarm : Color.adaptive(light: "#A3BA9E", dark: "#A9C2A4")
    }

    private var leafDeepColor: Color {
        isInAutumnalRest ? AlbaTheme.accentSecondary : AlbaTheme.accentPrimaryDeep
    }
}
