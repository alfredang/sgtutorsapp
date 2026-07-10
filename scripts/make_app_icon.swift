// Generates the 1024x1024 App Store icon for Tertiary SGTutors:
// a white graduation cap with tassel over an open book, on the brand
// indigo gradient (matches the web app's #6366f1 → #4338ca palette).
// Usage: swift scripts/make_app_icon.swift <out.png>
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

let S = 1024
let outPath = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "AppIcon.png"

let cs = CGColorSpaceCreateDeviceRGB()
guard let ctx = CGContext(data: nil, width: S, height: S, bitsPerComponent: 8,
                          bytesPerRow: 0, space: cs,
                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
    fatalError("ctx")
}
func rgb(_ r: Double, _ g: Double, _ b: Double, _ a: Double = 1) -> CGColor {
    CGColor(colorSpace: cs, components: [CGFloat(r/255), CGFloat(g/255), CGFloat(b/255), CGFloat(a)])!
}

// Background: indigo gradient
let grad = CGGradient(colorsSpace: cs,
                      colors: [rgb(99, 102, 241), rgb(67, 56, 202)] as CFArray,
                      locations: [0, 1])!
ctx.drawLinearGradient(grad, start: CGPoint(x: 0, y: S), end: CGPoint(x: 0, y: 0), options: [])

let white = rgb(255, 255, 255)
let cx = 512.0

// ---- Open book (bottom) ----
let bookTop = 330.0, bookBottom = 180.0, bookHalf = 300.0
for dir in [-1.0, 1.0] {
    ctx.beginPath()
    ctx.move(to: CGPoint(x: cx, y: bookTop))
    ctx.addQuadCurve(to: CGPoint(x: cx + dir * bookHalf, y: bookTop + 40),
                     control: CGPoint(x: cx + dir * bookHalf * 0.55, y: bookTop + 75))
    ctx.addLine(to: CGPoint(x: cx + dir * bookHalf, y: bookBottom + 40))
    ctx.addQuadCurve(to: CGPoint(x: cx, y: bookBottom),
                     control: CGPoint(x: cx + dir * bookHalf * 0.55, y: bookBottom + 75))
    ctx.closePath()
    ctx.setFillColor(white)
    ctx.fillPath()
    // page lines
    ctx.setStrokeColor(rgb(99, 102, 241, 0.45))
    ctx.setLineWidth(10)
    ctx.setLineCap(.round)
    for i in 1...3 {
        let t = Double(i) / 4.0
        let y = bookBottom + (bookTop - bookBottom) * t + 18
        ctx.beginPath()
        ctx.move(to: CGPoint(x: cx + dir * 52, y: y))
        ctx.addLine(to: CGPoint(x: cx + dir * (bookHalf - 60), y: y + 26))
        ctx.strokePath()
    }
}
// spine
ctx.setStrokeColor(rgb(67, 56, 202))
ctx.setLineWidth(14)
ctx.beginPath()
ctx.move(to: CGPoint(x: cx, y: bookBottom))
ctx.addLine(to: CGPoint(x: cx, y: bookTop))
ctx.strokePath()

// ---- Graduation cap (top) ----
let capCY = 640.0, capW = 340.0, capH = 120.0
// mortarboard diamond
ctx.beginPath()
ctx.move(to: CGPoint(x: cx, y: capCY + capH))
ctx.addLine(to: CGPoint(x: cx + capW, y: capCY))
ctx.addLine(to: CGPoint(x: cx, y: capCY - capH))
ctx.addLine(to: CGPoint(x: cx - capW, y: capCY))
ctx.closePath()
ctx.setFillColor(white)
ctx.fillPath()
// cap base (below diamond)
ctx.beginPath()
ctx.move(to: CGPoint(x: cx - 150, y: capCY - 40))
ctx.addLine(to: CGPoint(x: cx + 150, y: capCY - 40))
ctx.addLine(to: CGPoint(x: cx + 150, y: capCY - 150))
ctx.addQuadCurve(to: CGPoint(x: cx - 150, y: capCY - 150),
                 control: CGPoint(x: cx, y: capCY - 210))
ctx.closePath()
ctx.setFillColor(rgb(238, 242, 255))
ctx.fillPath()
// button on top
ctx.setFillColor(rgb(67, 56, 202))
ctx.fillEllipse(in: CGRect(x: cx - 16, y: capCY - 16 + capH * 0 , width: 32, height: 32))
// tassel: from center to right edge, hanging down
ctx.setStrokeColor(rgb(255, 200, 60))
ctx.setLineWidth(16)
ctx.setLineCap(.round)
ctx.beginPath()
ctx.move(to: CGPoint(x: cx, y: capCY))
ctx.addLine(to: CGPoint(x: cx + capW - 40, y: capCY - 10))
ctx.addLine(to: CGPoint(x: cx + capW - 40, y: capCY - 170))
ctx.strokePath()
ctx.setFillColor(rgb(255, 200, 60))
ctx.fillEllipse(in: CGRect(x: cx + capW - 40 - 26, y: capCY - 170 - 60, width: 52, height: 76))

guard let img = ctx.makeImage(),
      let dest = CGImageDestinationCreateWithURL(URL(fileURLWithPath: outPath) as CFURL,
                                                 UTType.png.identifier as CFString, 1, nil) else {
    fatalError("write")
}
CGImageDestinationAddImage(dest, img, nil)
CGImageDestinationFinalize(dest)
print("wrote \(outPath)")
