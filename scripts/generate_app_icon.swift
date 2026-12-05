#!/usr/bin/env swift
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

struct IconPalette {
    let filename: String
    let bgTop: (CGFloat, CGFloat, CGFloat)
    let bgBottom: (CGFloat, CGFloat, CGFloat)
    let glowInner: (CGFloat, CGFloat, CGFloat, CGFloat)
    let glowMid: (CGFloat, CGFloat, CGFloat, CGFloat)
    let sunDisc: (CGFloat, CGFloat, CGFloat, CGFloat)
    let hillBack: (CGFloat, CGFloat, CGFloat, CGFloat)
    let hillFront: (CGFloat, CGFloat, CGFloat, CGFloat)
    let shadowColor: (CGFloat, CGFloat, CGFloat, CGFloat)
    let canopyDeep: (CGFloat, CGFloat, CGFloat, CGFloat)
    let canopyMid: (CGFloat, CGFloat, CGFloat, CGFloat)
    let canopyLight: (CGFloat, CGFloat, CGFloat, CGFloat)
    let trunk: (CGFloat, CGFloat, CGFloat)
    let petal: (CGFloat, CGFloat, CGFloat, CGFloat)
    let petalCenter: (CGFloat, CGFloat, CGFloat, CGFloat)
    let fruitWarm: (CGFloat, CGFloat, CGFloat, CGFloat)
    let fruitGold: (CGFloat, CGFloat, CGFloat, CGFloat)
    let mote: (CGFloat, CGFloat, CGFloat, CGFloat)
}

let lightPalette = IconPalette(
    filename: "AppIcon.png",
    bgTop: (250, 247, 242),          // #FAF7F2 carta pergamena
    bgBottom: (237, 228, 211),       // #EDE4D3 sabbia chiara
    glowInner: (235, 200, 164, 0.52),
    glowMid: (200, 138, 112, 0.16),
    sunDisc: (235, 194, 158, 0.42),
    hillBack: (227, 217, 201, 0.85),
    hillFront: (218, 224, 210, 0.92), // morbido salvia-sabbia
    shadowColor: (91, 72, 61, 0.16),
    canopyDeep: (107, 132, 107, 1.0), // #6B846B muschio tenue
    canopyMid: (143, 169, 143, 0.98), // #8FA98F salvia pastello
    canopyLight: (166, 189, 163, 0.96),
    trunk: (84, 65, 54),              // #544136 cacao caldo
    petal: (250, 244, 236, 0.98),
    petalCenter: (200, 138, 112, 1.0),// #C88A70 terracotta
    fruitWarm: (200, 138, 112, 1.0),
    fruitGold: (214, 166, 86, 1.0),   // ocra dorata
    mote: (235, 198, 152, 0.65)
)

let darkPalette = IconPalette(
    filename: "AppIcon-Dark.png",
    bgTop: (40, 33, 28),              // #28211C noce notturno
    bgBottom: (23, 19, 16),           // #171310 espresso caldo
    glowInner: (200, 138, 112, 0.34),
    glowMid: (166, 138, 115, 0.12),
    sunDisc: (214, 155, 130, 0.22),
    hillBack: (48, 40, 34, 0.90),
    hillFront: (53, 62, 51, 0.92),
    shadowColor: (10, 8, 6, 0.35),
    canopyDeep: (96, 122, 96, 1.0),
    canopyMid: (132, 160, 132, 0.98),
    canopyLight: (160, 187, 158, 0.96),
    trunk: (142, 113, 95),            // nocciola chiara leggibile su fondo scuro
    petal: (244, 234, 221, 0.98),
    petalCenter: (214, 155, 130, 1.0),
    fruitWarm: (214, 155, 130, 1.0),
    fruitGold: (222, 179, 102, 1.0),
    mote: (224, 186, 138, 0.48)
)

let tintedPalette = IconPalette(
    filename: "AppIcon-Tinted.png",
    bgTop: (34, 34, 34),
    bgBottom: (18, 18, 18),
    glowInner: (140, 140, 140, 0.28),
    glowMid: (90, 90, 90, 0.10),
    sunDisc: (128, 128, 128, 0.22),
    hillBack: (52, 52, 52, 0.92),
    hillFront: (66, 66, 66, 0.95),
    shadowColor: (10, 10, 10, 0.45),
    canopyDeep: (148, 148, 148, 1.0),
    canopyMid: (192, 192, 192, 0.98),
    canopyLight: (224, 224, 224, 0.98),
    trunk: (88, 88, 88),
    petal: (252, 252, 252, 1.0),
    petalCenter: (130, 130, 130, 1.0),
    fruitWarm: (240, 240, 240, 1.0),
    fruitGold: (246, 246, 246, 1.0),
    mote: (220, 220, 220, 0.45)
)

let sRGB = CGColorSpace(name: CGColorSpace.sRGB)!
let size = 1024
let scriptDir = URL(fileURLWithPath: CommandLine.arguments[0]).deletingLastPathComponent()
let repoRoot = scriptDir.deletingLastPathComponent()
let appIconDir = repoRoot.appendingPathComponent("Alba/Assets.xcassets/AppIcon.appiconset", isDirectory: true)

func color(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1.0) -> CGColor {
    CGColor(colorSpace: sRGB, components: [r / 255.0, g / 255.0, b / 255.0, a])!
}

func drawBlossom(in ctx: CGContext, cx: CGFloat, cy: CGFloat, r: CGFloat, petal: CGColor, center: CGColor) {
    ctx.setFillColor(petal)
    for i in 0..<5 {
        let angle = CGFloat(i) * (.pi * 2.0 / 5.0) - .pi / 2.0
        let px = cx + cos(angle) * r * 0.68
        let py = cy + sin(angle) * r * 0.68
        ctx.fillEllipse(in: CGRect(x: px - r * 0.56, y: py - r * 0.56, width: r * 1.12, height: r * 1.12))
    }
    ctx.setFillColor(center)
    let cr = r * 0.44
    ctx.fillEllipse(in: CGRect(x: cx - cr, y: cy - cr, width: cr * 2, height: cr * 2))
}

func drawLeaf(in ctx: CGContext, origin: CGPoint, angle: CGFloat, length: CGFloat, width: CGFloat, fill: CGColor) {
    let dx = cos(angle), dy = sin(angle)
    let nx = -dy, ny = dx
    let tip = CGPoint(x: origin.x + dx * length, y: origin.y + dy * length)
    let c1 = CGPoint(x: origin.x + dx * length * 0.46 + nx * width, y: origin.y + dy * length * 0.46 + ny * width)
    let c2 = CGPoint(x: origin.x + dx * length * 0.46 - nx * width, y: origin.y + dy * length * 0.46 - ny * width)
    let path = CGMutablePath()
    path.move(to: origin)
    path.addQuadCurve(to: tip, control: c1)
    path.addQuadCurve(to: origin, control: c2)
    path.closeSubpath()
    ctx.addPath(path)
    ctx.setFillColor(fill)
    ctx.fillPath()
}

func render(_ p: IconPalette) throws {
    // CGImageAlphaInfo.noneSkipLast genera un'immagine RGB opaca (senza canale alpha nel PNG finale)
    guard let ctx = CGContext(
        data: nil,
        width: size,
        height: size,
        bitsPerComponent: 8,
        bytesPerRow: size * 4,
        space: sRGB,
        bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
    ) else {
        fatalError("Impossibile creare CGContext per \(p.filename)")
    }

    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)

    let rect = CGRect(x: 0, y: 0, width: size, height: size)

    // 1. Sfondo sfumato opaco
    let bgGrad = CGGradient(
        colorsSpace: sRGB,
        colors: [
            color(p.bgTop.0, p.bgTop.1, p.bgTop.2),
            color(p.bgBottom.0, p.bgBottom.1, p.bgBottom.2)
        ] as CFArray,
        locations: [0.0, 1.0]
    )!
    ctx.drawLinearGradient(
        bgGrad,
        start: CGPoint(x: 512, y: 1024),
        end: CGPoint(x: 512, y: 0),
        options: []
    )

    // 2. Alone alba radiale
    let sunCenter = CGPoint(x: 512, y: 545)
    let glowGrad = CGGradient(
        colorsSpace: sRGB,
        colors: [
            color(p.glowInner.0, p.glowInner.1, p.glowInner.2, p.glowInner.3),
            color(p.glowMid.0, p.glowMid.1, p.glowMid.2, p.glowMid.3),
            color(p.bgTop.0, p.bgTop.1, p.bgTop.2, 0.0)
        ] as CFArray,
        locations: [0.0, 0.55, 1.0]
    )!
    ctx.drawRadialGradient(
        glowGrad,
        startCenter: sunCenter,
        startRadius: 24,
        endCenter: sunCenter,
        endRadius: 430,
        options: []
    )

    // Disco solare minimal dietro la chioma
    ctx.setFillColor(color(p.sunDisc.0, p.sunDisc.1, p.sunDisc.2, p.sunDisc.3))
    ctx.fillEllipse(in: CGRect(x: 282, y: 318, width: 460, height: 460))

    // 3. Collinette morbide in basso
    let backHill = CGMutablePath()
    backHill.move(to: CGPoint(x: -10, y: -10))
    backHill.addLine(to: CGPoint(x: -10, y: 242))
    backHill.addQuadCurve(to: CGPoint(x: 1034, y: 256), control: CGPoint(x: 420, y: 332))
    backHill.addLine(to: CGPoint(x: 1034, y: -10))
    backHill.closeSubpath()
    ctx.addPath(backHill)
    ctx.setFillColor(color(p.hillBack.0, p.hillBack.1, p.hillBack.2, p.hillBack.3))
    ctx.fillPath()

    let frontHill = CGMutablePath()
    frontHill.move(to: CGPoint(x: -10, y: -10))
    frontHill.addLine(to: CGPoint(x: -10, y: 218))
    frontHill.addQuadCurve(to: CGPoint(x: 1034, y: 214), control: CGPoint(x: 525, y: 318))
    frontHill.addLine(to: CGPoint(x: 1034, y: -10))
    frontHill.closeSubpath()
    ctx.addPath(frontHill)
    ctx.setFillColor(color(p.hillFront.0, p.hillFront.1, p.hillFront.2, p.hillFront.3))
    ctx.fillPath()

    // Ombra ellittica sotto il tronco
    ctx.setFillColor(color(p.shadowColor.0, p.shadowColor.1, p.shadowColor.2, p.shadowColor.3))
    ctx.fillEllipse(in: CGRect(x: 342, y: 246, width: 340, height: 34))

    // 4. Particelle di linfa flottanti
    let motes: [(CGFloat, CGFloat, CGFloat)] = [
        (308, 385, 11),
        (366, 442, 8),
        (686, 405, 10),
        (648, 355, 7),
        (430, 350, 7)
    ]
    ctx.setFillColor(color(p.mote.0, p.mote.1, p.mote.2, p.mote.3))
    for (mx, my, mr) in motes {
        ctx.fillEllipse(in: CGRect(x: mx - mr, y: my - mr, width: mr * 2, height: mr * 2))
    }

    // 5. Tronco elegante rastremato con radici e rami a Y
    let trunkColor = color(p.trunk.0, p.trunk.1, p.trunk.2)
    let trunk = CGMutablePath()
    trunk.move(to: CGPoint(x: 454, y: 262))
    trunk.addCurve(
        to: CGPoint(x: 492, y: 558),
        control1: CGPoint(x: 490, y: 336),
        control2: CGPoint(x: 488, y: 458)
    )
    trunk.addLine(to: CGPoint(x: 532, y: 558))
    trunk.addCurve(
        to: CGPoint(x: 570, y: 262),
        control1: CGPoint(x: 536, y: 458),
        control2: CGPoint(x: 534, y: 336)
    )
    trunk.closeSubpath()
    ctx.addPath(trunk)
    ctx.setFillColor(trunkColor)
    ctx.fillPath()

    ctx.setStrokeColor(trunkColor)
    ctx.setLineCap(.round)

    ctx.setLineWidth(24)
    ctx.move(to: CGPoint(x: 508, y: 458))
    ctx.addQuadCurve(to: CGPoint(x: 374, y: 568), control: CGPoint(x: 446, y: 496))
    ctx.strokePath()

    ctx.setLineWidth(24)
    ctx.move(to: CGPoint(x: 516, y: 468))
    ctx.addQuadCurve(to: CGPoint(x: 650, y: 574), control: CGPoint(x: 578, y: 506))
    ctx.strokePath()

    ctx.setLineWidth(18)
    ctx.move(to: CGPoint(x: 512, y: 516))
    ctx.addQuadCurve(to: CGPoint(x: 512, y: 636), control: CGPoint(x: 506, y: 576))
    ctx.strokePath()

    // 6. Chioma organica stratificata (molto leggibile anche a 60pt)
    let deep = color(p.canopyDeep.0, p.canopyDeep.1, p.canopyDeep.2, p.canopyDeep.3)
    let mid = color(p.canopyMid.0, p.canopyMid.1, p.canopyMid.2, p.canopyMid.3)
    let light = color(p.canopyLight.0, p.canopyLight.1, p.canopyLight.2, p.canopyLight.3)

    // Strato posteriore profondo
    ctx.setFillColor(deep)
    ctx.fillEllipse(in: CGRect(x: 242, y: 492, width: 540, height: 326))

    // Lobi laterali salvia
    ctx.setFillColor(mid)
    ctx.fillEllipse(in: CGRect(x: 192, y: 510, width: 320, height: 222))
    ctx.fillEllipse(in: CGRect(x: 512, y: 514, width: 320, height: 218))

    // Corona superiore luminosa
    ctx.setFillColor(light)
    ctx.fillEllipse(in: CGRect(x: 298, y: 598, width: 428, height: 244))

    // Piccole foglioline esterne minimali per organicità
    drawLeaf(in: ctx, origin: CGPoint(x: 264, y: 716), angle: 2.25, length: 58, width: 26, fill: mid)
    drawLeaf(in: ctx, origin: CGPoint(x: 748, y: 718), angle: 0.88, length: 56, width: 25, fill: mid)
    drawLeaf(in: ctx, origin: CGPoint(x: 498, y: 828), angle: 1.45, length: 54, width: 24, fill: light)

    // Riquadro tronco inferiore visibile fino alla base della chioma (nitidezza)
    ctx.setStrokeColor(trunkColor)
    ctx.setLineWidth(20)
    ctx.move(to: CGPoint(x: 508, y: 452))
    ctx.addQuadCurve(to: CGPoint(x: 422, y: 526), control: CGPoint(x: 465, y: 482))
    ctx.strokePath()
    ctx.move(to: CGPoint(x: 516, y: 460))
    ctx.addQuadCurve(to: CGPoint(x: 602, y: 528), control: CGPoint(x: 560, y: 488))
    ctx.strokePath()

    // 7. Fiori editoriali dell'Albero in Fioritura & piccoli frutti caldi
    let petalCol = color(p.petal.0, p.petal.1, p.petal.2, p.petal.3)
    let centerCol = color(p.petalCenter.0, p.petalCenter.1, p.petalCenter.2, p.petalCenter.3)

    let blossoms: [(CGFloat, CGFloat, CGFloat)] = [
        (366, 650, 26),
        (518, 742, 30),
        (658, 654, 25),
        (446, 712, 20),
        (596, 716, 21)
    ]
    for (bx, by, br) in blossoms {
        drawBlossom(in: ctx, cx: bx, cy: by, r: br, petal: petalCol, center: centerCol)
    }

    // Due tocchi caldi terracotta e ocra (frutti / gemme)
    let fruits: [(CGFloat, CGFloat, CGFloat, CGColor)] = [
        (456, 586, 18, color(p.fruitWarm.0, p.fruitWarm.1, p.fruitWarm.2, p.fruitWarm.3)),
        (586, 594, 17, color(p.fruitGold.0, p.fruitGold.1, p.fruitGold.2, p.fruitGold.3))
    ]
    for (fx, fy, fr, fc) in fruits {
        ctx.setFillColor(fc)
        ctx.fillEllipse(in: CGRect(x: fx - fr, y: fy - fr, width: fr * 2, height: fr * 2))
        ctx.setFillColor(color(255, 255, 255, 0.35))
        ctx.fillEllipse(in: CGRect(x: fx - fr * 0.45, y: fy + fr * 0.08, width: fr * 0.45, height: fr * 0.45))
    }

    _ = rect
    guard let cgImage = ctx.makeImage() else {
        fatalError("Impossibile creare CGImage per \(p.filename)")
    }

    let outURL = appIconDir.appendingPathComponent(p.filename)
    guard let dest = CGImageDestinationCreateWithURL(outURL as CFURL, UTType.png.identifier as CFString, 1, nil) else {
        fatalError("Impossibile creare destination PNG per \(p.filename)")
    }
    CGImageDestinationAddImage(dest, cgImage, nil)
    guard CGImageDestinationFinalize(dest) else {
        fatalError("Salvataggio fallito per \(p.filename)")
    }
    print("✓ Generata icona opaca: \(outURL.lastPathComponent)")
}

try render(lightPalette)
try render(darkPalette)
try render(tintedPalette)
