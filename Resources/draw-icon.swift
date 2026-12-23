import Cocoa
// Draws the Hide icon in every size macOS asks for: swift draw-icon.swift <output folder>
let out = CommandLine.arguments[1]
func draw(_ px: Int, _ pt: Int) -> CGImage {
    let c = CGContext(data: nil, width: px, height: px, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    let k = CGFloat(px) / 1024; c.scaleBy(x: k, y: k)
    let small = pt <= 32
    func gray(_ w: CGFloat, _ a: CGFloat = 1) -> CGColor { CGColor(srgbRed: w, green: w, blue: w + (w < 1 ? 0.012 : 0), alpha: a) }
    let inset: CGFloat = small ? 64 : 100
    let r = CGRect(x: inset, y: inset, width: 1024 - inset * 2, height: 1024 - inset * 2)
    let shape = CGPath(roundedRect: r, cornerWidth: r.width * 0.2257, cornerHeight: r.width * 0.2257, transform: nil)
    c.saveGState(); c.setShadow(offset: CGSize(width: 0, height: -10 * k), blur: 24 * k, color: gray(0, 0.3)); c.addPath(shape); c.setFillColor(gray(1)); c.fillPath(); c.restoreGState()
    c.saveGState(); c.addPath(shape); c.clip()
    c.drawLinearGradient(CGGradient(colorsSpace: nil, colors: [gray(1), gray(0.86)] as CFArray, locations: [0, 1])!, start: CGPoint(x: 0, y: r.maxY), end: CGPoint(x: 0, y: r.minY), options: [])
    c.addPath(shape); c.setStrokeColor(gray(0, 0.14)); c.setLineWidth(small ? 40 : 8); c.strokePath(); c.restoreGState()
    let radius: CGFloat = small ? 104 : 92, step: CGFloat = small ? 262 : 226
    for (x, a) in [(512 - step, small ? 0.3 : 0.2), (512, small ? 0.6 : 0.5), (512 + step, 1)] as [(CGFloat, CGFloat)] {
        c.setFillColor(gray(0.11, a)); c.fillEllipse(in: CGRect(x: x - radius, y: 512 - radius, width: radius * 2, height: radius * 2))
    }
    return c.makeImage()!
}
for pt in [16, 32, 128, 256, 512] { for s in [1, 2] {
    let rep = NSBitmapImageRep(cgImage: draw(pt * s, pt))
    try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "\(out)/icon_\(pt)x\(pt)\(s == 2 ? "@2x" : "").png"))
} }
