#!/usr/bin/env swift
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let size = 1024
let colorSpace = CGColorSpaceCreateDeviceRGB()
guard let ctx = CGContext(
    data: nil,
    width: size,
    height: size,
    bitsPerComponent: 8,
    bytesPerRow: 0,
    space: colorSpace,
    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
) else {
    fatalError("Impossibile creare CGContext")
}

func cgColor(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1.0) -> CGColor {
    CGColor(colorSpace: colorSpace, components: [r / 255.0, g / 255.0, b / 255.0, a])!
}

//Sfondo crema #F6F1E9 -> sabbia chiara #EDE4D3
let bgColors = [cgColor(250, 247, 242), cgColor(237, 228, 211)] as CFArray
let bgGradient = CGGradient(colorsSpace: colorSpace, colors: bgColors, locations: [0.0, 1.0])!
ctx.drawLinearGradient(
    bgGradient,
    start: CGPoint(x: 0, y: CGFloat(size)),
    end: CGPoint(x: CGFloat(size), y: 0),
    options: []
)

// Alone alba caldo dietro l'albero (#C88A70 + #EDE4D3)
let sunCenter = CGPoint(x: 512, y: 540)
let sunColors = [
    cgColor(200, 138, 112, 0.42),
    cgColor(237, 228, 211, 0.25),
    cgColor(246, 241, 233, 0.0)
] as CFArray
let sunGradient = CGGradient(colorsSpace: colorSpace, colors: sunColors, locations: [0.0, 0.55, 1.0])!
ctx.drawRadialGradient(
    sunGradient,
    startCenter: sunCenter,
    startRadius: 20,
    endCenter: sunCenter,
    endRadius: 410,
    options: []
)

// Cerchio solare tenue
ctx.setFillColor(cgColor(232, 189, 152, 0.38))
ctx.fillEllipse(in: CGRect(x: 312, y: 340, width: 400, height: 400))

// Collinetta inferiore morbida in sabbia/muschio
ctx.saveGState()
let hillPath = CGMutablePath()
hillPath.move(to: CGPoint(x: 0, y: 0))
hillPath.addLine(to: CGPoint(x: 0, y: 260))
hillPath.addCurve(
    to: CGPoint(x: 1024, y: 245),
    control1: CGPoint(x: 320, y: 335),
    control2: CGPoint(x: 700, y: 315)
)
hillPath.addLine(to: CGPoint(x: 1024, y: 0))
hillPath.closeSubpath()
ctx.addPath(hillPath)
ctx.setFillColor(cgColor(223, 211, 193, 0.9))
ctx.fillPath()
ctx.restoreGState()

// Chioma organica a strati (#8FA98F e #6B846B)
func drawCanopyBlob(cx: CGFloat, cy: CGFloat, rx: CGFloat, ry: CGFloat, color: CGColor) {
    ctx.setFillColor(color)
    ctx.fillEllipse(in: CGRect(x: cx - rx, y: cy - ry, width: rx * 2, height: ry * 2))
}

drawCanopyBlob(cx: 512, cy: 615, rx: 220, ry: 175, color: cgColor(107, 132, 107, 0.92))
drawCanopyBlob(cx: 385, cy: 560, rx: 145, ry: 125, color: cgColor(143, 169, 143, 0.95))
drawCanopyBlob(cx: 640, cy: 565, rx: 145, ry: 125, color: cgColor(143, 169, 143, 0.95))
drawCanopyBlob(cx: 512, cy: 690, rx: 155, ry: 120, color: cgColor(156, 181, 156, 0.95))

// Tronco e rami in cacao caldo (#5B483D)
ctx.setFillColor(cgColor(91, 72, 61))
let trunk = CGMutablePath()
trunk.move(to: CGPoint(x: 472, y: 255))
trunk.addCurve(
    to: CGPoint(x: 492, y: 525),
    control1: CGPoint(x: 495, y: 330),
    control2: CGPoint(x: 492, y: 440)
)
trunk.addLine(to: CGPoint(x: 532, y: 525))
trunk.addCurve(
    to: CGPoint(x: 552, y: 255),
    control1: CGPoint(x: 532, y: 440),
    control2: CGPoint(x: 529, y: 330)
)
trunk.closeSubpath()
ctx.addPath(trunk)
ctx.fillPath()

// Rami
ctx.setStrokeColor(cgColor(91, 72, 61))
ctx.setLineCap(.round)
ctx.setLineWidth(20)
ctx.move(to: CGPoint(x: 512, y: 445))
ctx.addQuadCurve(to: CGPoint(x: 405, y: 545), control: CGPoint(x: 465, y: 480))
ctx.strokePath()

ctx.setLineWidth(18)
ctx.move(to: CGPoint(x: 512, y: 465))
ctx.addQuadCurve(to: CGPoint(x: 615, y: 555), control: CGPoint(x: 560, y: 500))
ctx.strokePath()

// Piccoli frutti/gemme terracotta e oro sulla chioma
let blossoms: [(CGFloat, CGFloat, CGFloat, CGColor)] = [
    (410, 620, 14, cgColor(250, 247, 242, 0.95)),
    (605, 635, 13, cgColor(250, 247, 242, 0.95)),
    (520, 735, 15, cgColor(200, 138, 112, 0.95)),
    (465, 555, 12, cgColor(216, 175, 99, 0.95)),
    (575, 560, 12, cgColor(200, 138, 112, 0.95))
]
for (bx, by, r, c) in blossoms {
    ctx.setFillColor(c)
    ctx.fillEllipse(in: CGRect(x: bx - r, y: by - r, width: r * 2, height: r * 2))
}

guard let cgImage = ctx.makeImage() else {
    fatalError("Impossibile generare immagine")
}

let outputURL = URL(fileURLWithPath: "/Users/andre/Desktop/Alba/Alba/Assets.xcassets/AppIcon.appiconset/AppIcon.png")
guard let dest = CGImageDestinationCreateWithURL(outputURL as CFURL, UTType.png.identifier as CFString, 1, nil) else {
    fatalError("Impossibile creare destination PNG")
}
CGImageDestinationAddImage(dest, cgImage, nil)
if !CGImageDestinationFinalize(dest) {
    fatalError("Salvataggio PNG fallito")
}
print("AppIcon generata con successo in \(outputURL.path)")
