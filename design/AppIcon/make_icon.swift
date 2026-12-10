// XUsAll family app icon: white field, the XUsAll rainbow ring, one black line glyph.
// Same ring, margins and line weight as XUsMusic and XUsResidency. Drawn on a 1024 grid.
//   swift make_icon.swift <out.png> <light|dark|tinted> <design> [size] [all|glyph|foreground|round]
// all = opaque full-bleed background (no alpha). glyph = transparent background
// (iOS dark and tinted icons). foreground = transparent, shrunk into Android's
// adaptive-icon safe zone (66 of 108 dp). round = the full icon in a circle (old Android launchers).
// Designs: memories photos contacts currency shopping calendar democracy pomodoro notes xusall
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let a = CommandLine.arguments
let out = a[1], mode = a[2], design = a[3]
let size = a.count > 4 ? Int(a[4])! : 1024
let layer = a.count > 5 ? a[5] : "all"
let opaque = layer == "all"   // "round": transparent corners, the full icon clipped to a circle
let cs = CGColorSpace(name: CGColorSpace.sRGB)!
let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: cs,
                    bitmapInfo: (opaque ? CGImageAlphaInfo.noneSkipLast : CGImageAlphaInfo.premultipliedLast).rawValue)!
let s = CGFloat(size) / 1024
ctx.translateBy(x: 0, y: CGFloat(size)); ctx.scaleBy(x: s, y: -s)
func rgb(_ h: UInt32) -> CGColor { CGColor(colorSpace: cs, components: [CGFloat((h >> 16) & 255) / 255, CGFloat((h >> 8) & 255) / 255, CGFloat(h & 255) / 255, 1])! }
let paper = mode == "light" ? rgb(0xFFFFFF) : rgb(0x000000)
let ink = mode == "light" ? rgb(0x000000) : rgb(0xFFFFFF)
/// Paints "background" over part of the drawing: paper when opaque, a hole when transparent.
func knockout(_ r: CGRect) {
    if opaque || layer == "round" { ctx.setFillColor(paper); ctx.fill(r) }
    else { ctx.saveGState(); ctx.setBlendMode(.clear); ctx.fill(r); ctx.restoreGState() }
}
let C = CGPoint(x: 512, y: 512), L: CGFloat = 36
if opaque { ctx.setFillColor(paper); ctx.fill(CGRect(x: 0, y: 0, width: 1024, height: 1024)) }
if layer == "round" { ctx.addEllipse(in: CGRect(x: 0, y: 0, width: 1024, height: 1024)); ctx.clip(); ctx.setFillColor(paper); ctx.fill(CGRect(x: 0, y: 0, width: 1024, height: 1024)) }
if layer == "foreground" {   // Android: launchers show the middle 72 of 108 dp. At 0.68 the ring
    // sits in that circle with the same margin as on iPhone (well inside the 66 dp safe zone).
    let f: CGFloat = 0.68
    ctx.translateBy(x: 512, y: 512); ctx.scaleBy(x: f, y: f); ctx.translateBy(x: -512, y: -512)
}

// Rainbow ring, identical to XUsMusic / XUsResidency.
ctx.saveGState()
ctx.addArc(center: C, radius: 300, startAngle: 0, endAngle: .pi * 2, clockwise: false)
ctx.setLineWidth(40); ctx.replacePathWithStrokedPath(); ctx.clip()
if mode == "tinted" { ctx.setFillColor(rgb(0xFFFFFF)); ctx.fill(CGRect(x: 0, y: 0, width: 1024, height: 1024)) } else {
let hues: [UInt32] = [0xFF2D55, 0xFF3B30, 0xFF9500, 0xFFCC00, 0x34C759, 0x00C7BE, 0x007AFF, 0x5856D6, 0xAF52DE, 0xFF2D55]
func comp(_ h: UInt32) -> [CGFloat] { [CGFloat((h >> 16) & 255), CGFloat((h >> 8) & 255), CGFloat(h & 255)].map { $0 / 255 } }
for i in 0..<1440 {
    let f = CGFloat(i) / 1440 * CGFloat(hues.count - 1), k = min(Int(f), hues.count - 2), u = f - CGFloat(k)
    let x = comp(hues[k]), y = comp(hues[k + 1])
    ctx.setFillColor(CGColor(colorSpace: cs, components: [x[0] + (y[0] - x[0]) * u, x[1] + (y[1] - x[1]) * u, x[2] + (y[2] - x[2]) * u, 1])!)
    let a0 = -CGFloat.pi / 2 + CGFloat(i) / 1440 * 2 * .pi
    ctx.move(to: C); ctx.addArc(center: C, radius: 360, startAngle: a0, endAngle: a0 + 2 * .pi / 1440 * 1.6, clockwise: false)
    ctx.closePath(); ctx.fillPath()
}
}
ctx.restoreGState()

// Glyphs are drawn on the 1024 grid, then scaled about the centre so they sit
// with the same margin as XUsMusic's note. Line weights stay constant.
let k: CGFloat = 0.8
ctx.translateBy(x: 512, y: 512); ctx.scaleBy(x: k, y: k); ctx.translateBy(x: -512, y: -512)
// Drawing helpers (y grows downward).
func P(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }
func stroke(_ p: CGPath, _ w: CGFloat = L) {
    ctx.addPath(p); ctx.setStrokeColor(ink); ctx.setLineWidth(w / k); ctx.setLineCap(.round); ctx.setLineJoin(.round); ctx.strokePath()
}
func fill(_ p: CGPath) { ctx.addPath(p); ctx.setFillColor(ink); ctx.fillPath() }
func circle(_ c: CGPoint, _ r: CGFloat) -> CGPath { CGPath(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r), transform: nil) }
func line(_ pts: CGPoint...) -> CGPath { let p = CGMutablePath(); p.addLines(between: pts); return p }
func rrect(_ r: CGRect, _ k: CGFloat) -> CGPath { CGPath(roundedRect: r, cornerWidth: k, cornerHeight: k, transform: nil) }
/// Arc through angles in degrees (0 = right, 90 = down), as a polyline.
func arc(_ c: CGPoint, _ r: CGFloat, _ from: CGFloat, _ to: CGFloat, into p: CGMutablePath, move: Bool, ry: CGFloat? = nil) {
    let n = 120
    for i in 0...n {
        let t = (from + (to - from) * CGFloat(i) / CGFloat(n)) * .pi / 180
        let q = P(c.x + r * cos(t), c.y + (ry ?? r) * sin(t))
        if i == 0 && move { p.move(to: q) } else { p.addLine(to: q) }
    }
}

switch design {
case "memories":   // eye with a solid pupil
    let e = CGMutablePath()
    e.move(to: P(292, 512))
    e.addQuadCurve(to: P(732, 512), control: P(512, 296))
    e.addQuadCurve(to: P(292, 512), control: P(512, 728))
    e.closeSubpath(); stroke(e)
    fill(circle(C, 104))   // solid pupil (the old iris ring plus its line, filled in)

case "photos", "photos-a":   // butterfly: four outlined oval wings meeting in a solid centre (chosen 2026-12-10)
    func wingA(_ c: CGPoint, _ rx: CGFloat, _ ry: CGFloat, _ deg: CGFloat) -> CGPath {
        var t = CGAffineTransform(translationX: c.x, y: c.y).rotated(by: deg * .pi / 180)
        return CGPath(ellipseIn: CGRect(x: -rx, y: -ry, width: 2 * rx, height: 2 * ry), transform: &t)
    }
    // Fill the small white slivers between the wings and the body: everything in the
    // middle band that is not inside a wing's own white interior turns black.
    var holes = CGMutablePath() as CGPath
    for side in [-1.0, 1.0] as [CGFloat] {
        holes = holes.union(wingA(P(512 + side * 142, 430), 124 - 17, 84 - 17, side * -38))
        holes = holes.union(wingA(P(512 + side * 112, 600), 86 - 17, 60 - 17, side * 36))
    }
    fill(CGPath(ellipseIn: CGRect(x: 512 - 60, y: 436, width: 120, height: 190), transform: nil).subtracting(holes))
    for side in [-1.0, 1.0] as [CGFloat] {
        stroke(wingA(P(512 + side * 142, 430), 124, 84, side * -38), 34)
        stroke(wingA(P(512 + side * 112, 600), 86, 60, side * 36), 34)
    }
    stroke(line(P(512, 446), P(512, 628)), 40)

case "photos-b":   // solid: four filled wings, a white gap, then the body
    func wingB(_ c: CGPoint, _ rx: CGFloat, _ ry: CGFloat, _ deg: CGFloat) -> CGPath {
        var t = CGAffineTransform(translationX: c.x, y: c.y).rotated(by: deg * .pi / 180)
        return CGPath(ellipseIn: CGRect(x: -rx, y: -ry, width: 2 * rx, height: 2 * ry), transform: &t)
    }
    for side in [-1.0, 1.0] as [CGFloat] {
        fill(wingB(P(512 + side * 140, 432), 118, 80, side * -38))
        fill(wingB(P(512 + side * 112, 598), 80, 56, side * 36))
    }
    knockout(CGRect(x: 512 - 40, y: 300, width: 80, height: 420))
    stroke(line(P(512, 430), P(512, 640)), 40)

case "photos-c", "photos-d":   // each side's two oval wings merged into one shape: c outlined, d solid
    func ovalC(_ c: CGPoint, _ rx: CGFloat, _ ry: CGFloat, _ deg: CGFloat) -> CGPath {
        var t = CGAffineTransform(translationX: c.x, y: c.y).rotated(by: deg * .pi / 180)
        return CGPath(ellipseIn: CGRect(x: -rx, y: -ry, width: 2 * rx, height: 2 * ry), transform: &t)
    }
    for side in [-1.0, 1.0] as [CGFloat] {
        let up = ovalC(P(512 + side * 140, 434), 122, 84, side * -38)
        let lo = ovalC(P(512 + side * 108, 596), 84, 60, side * 36)
        let both = up.union(lo)
        if design == "photos-c" { stroke(both, 34) } else { fill(both) }
    }
    if design == "photos-d" { knockout(CGRect(x: 512 - 42, y: 300, width: 84, height: 420)) }
    stroke(line(P(512, 436), P(512, 636)), 40)

case "photos-e":   // teardrop wings, filled: round outer ends tapering to the body
    func drop(_ base: CGPoint, _ deg: CGFloat, _ len: CGFloat, _ r: CGFloat) -> CGPath {
        // A circle of radius r at distance len from base, joined to base by tangents.
        let a = deg * .pi / 180, c = P(base.x + len * cos(a), base.y + len * sin(a))
        let t = acos(r / len)
        let p = CGMutablePath()
        p.move(to: base)
        p.addLine(to: P(c.x + r * cos(a + .pi - t), c.y + r * sin(a + .pi - t)))
        p.addArc(center: c, radius: r, startAngle: a + .pi - t, endAngle: a - .pi + t, clockwise: true)
        p.closeSubpath(); return p
    }
    for side in [-1.0, 1.0] as [CGFloat] {
        let up = drop(P(512 + side * 40, 500), side > 0 ? -38 : -142, 210, 96)
        let lo = drop(P(512 + side * 40, 540), side > 0 ? 40 : 140, 150, 66)
        fill(up); fill(lo)
    }
    stroke(line(P(512, 436), P(512, 636)), 40)

case "photos-f":   // rounded triangles: angular upper wings, round lower wings, body
    for side in [-1.0, 1.0] as [CGFloat] {
        func X(_ dx: CGFloat) -> CGFloat { 512 + side * dx }
        let up = CGMutablePath()
        up.move(to: P(X(50), 500))
        up.addLine(to: P(X(232), 330))
        up.addQuadCurve(to: P(X(262), 360), control: P(X(262), 322))
        up.addLine(to: P(X(238), 476))
        up.addQuadCurve(to: P(X(206), 502), control: P(X(232), 502))
        up.closeSubpath(); stroke(up, 34)
        let lo = CGMutablePath()
        lo.move(to: P(X(50), 548))
        lo.addLine(to: P(X(196), 556))
        lo.addQuadCurve(to: P(X(212), 590), control: P(X(222), 560))
        lo.addLine(to: P(X(140), 680))
        lo.addQuadCurve(to: P(X(100), 680), control: P(X(120), 702))
        lo.closeSubpath(); stroke(lo, 34)
    }
    stroke(line(P(512, 440), P(512, 640)), 40)

case "contacts":   // person: head and shoulders
    stroke(circle(P(512, 418), 92))
    let b = CGMutablePath()
    b.move(to: P(352, 676))
    b.addCurve(to: P(672, 676), control1: P(352, 520), control2: P(672, 520))
    b.closeSubpath(); stroke(b)

case "currency":   // dollar sign: two wide oval bowls, open terminals, a centred bar
    let p = CGMutablePath(), rx: CGFloat = 116, ry: CGFloat = 90, top: CGFloat = 512 - ry
    arc(P(512, top), rx, -32, -270, into: p, move: true, ry: ry)          // top bowl: upper right, over, to the middle
    arc(P(512, top + 2 * ry), rx, -90, 148, into: p, move: false, ry: ry) // bottom bowl: middle, round, to lower left
    stroke(p, 40)
    stroke(line(P(512, top - ry - 56), P(512, top + 3 * ry + 56)), 40)

case "shopping":   // shopping bag with handle
    let bag = CGMutablePath()
    bag.move(to: P(348, 420)); bag.addLine(to: P(676, 420))
    bag.addLine(to: P(700, 700)); bag.addQuadCurve(to: P(670, 730), control: P(704, 730))
    bag.addLine(to: P(354, 730)); bag.addQuadCurve(to: P(324, 700), control: P(320, 730))
    bag.closeSubpath(); stroke(bag)
    let h = CGMutablePath(); h.move(to: P(432, 470)); h.addLine(to: P(432, 380))
    h.addCurve(to: P(592, 380), control1: P(432, 270), control2: P(592, 270)); h.addLine(to: P(592, 470)); stroke(h)

case "calendar":   // page with rings and a grid of days
    stroke(rrect(CGRect(x: 320, y: 340, width: 384, height: 360), 56))
    stroke(line(P(320, 430), P(704, 430)))
    stroke(line(P(424, 300), P(424, 372))); stroke(line(P(600, 300), P(600, 372)))
    for y in [508, 586] as [CGFloat] { for x in [400, 470, 540, 610] as [CGFloat] { fill(circle(P(x + 7, y), 19)) } }
    for x in [400, 470, 540] as [CGFloat] { fill(circle(P(x + 7, 650), 19)) }

case "democracy":  // ballot going into a box
    stroke(rrect(CGRect(x: 326, y: 500, width: 372, height: 210), 40))
    stroke(line(P(410, 560), P(614, 560)), 30)
    knockout(CGRect(x: 402, y: 300, width: 220, height: 200))
    let pp = CGMutablePath(); pp.move(to: P(420, 520)); pp.addLine(to: P(420, 330))
    pp.addQuadCurve(to: P(450, 300), control: P(420, 300)); pp.addLine(to: P(574, 300))
    pp.addQuadCurve(to: P(604, 330), control: P(604, 300)); pp.addLine(to: P(604, 520)); stroke(pp)
    stroke(line(P(466, 412), P(500, 446), P(560, 372)), 32)

case "pomodoro":   // stopwatch
    stroke(circle(P(512, 540), 172))
    stroke(line(P(472, 316), P(552, 316))); stroke(line(P(512, 316), P(512, 368)))
    stroke(line(P(650, 392), P(680, 362)), 32)
    stroke(line(P(512, 540), P(512, 448)), 34); stroke(line(P(512, 540), P(578, 576)), 34)
    fill(circle(P(512, 540), 24))

case "notes":      // page with a folded corner and lines
    let n = CGMutablePath()
    n.move(to: P(600, 300)); n.addLine(to: P(392, 300)); n.addQuadCurve(to: P(352, 340), control: P(352, 300))
    n.addLine(to: P(352, 684)); n.addQuadCurve(to: P(392, 724), control: P(352, 724))
    n.addLine(to: P(632, 724)); n.addQuadCurve(to: P(672, 684), control: P(672, 724))
    n.addLine(to: P(672, 372)); n.closeSubpath(); stroke(n)
    stroke(line(P(600, 300), P(600, 372), P(672, 372)))
    for y in [470, 550, 630] as [CGFloat] { stroke(line(P(424, y), P(y == 630 ? 540 : 600, y)), 32) }

case "xusall":     // the X
    stroke(line(P(392, 392), P(632, 632)), 64); stroke(line(P(632, 392), P(392, 632)), 64)

default: fatalError(design)
}

let img = ctx.makeImage()!
let d = CGImageDestinationCreateWithURL(URL(fileURLWithPath: out) as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(d, img, nil); CGImageDestinationFinalize(d)
