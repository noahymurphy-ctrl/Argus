import AppKit

// Renders the Argus icon: an amber all-seeing eye on deep slate.
func render(_ size: CGFloat) -> NSImage {
    let img = NSImage(size: NSSize(width: size, height: size))
    img.lockFocus()
    let ctx = NSGraphicsContext.current!.cgContext
    let s = size

    // Background: rounded square with slate radial gradient.
    let inset: CGFloat = s * 0.06
    let rect = CGRect(x: inset, y: inset, width: s - 2*inset, height: s - 2*inset)
    let path = CGPath(roundedRect: rect, cornerWidth: s*0.22, cornerHeight: s*0.22, transform: nil)
    ctx.addPath(path); ctx.clip()
    let cols = [CGColor(red: 0.09, green: 0.11, blue: 0.15, alpha: 1),
                CGColor(red: 0.04, green: 0.05, blue: 0.07, alpha: 1)] as CFArray
    let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: cols, locations: [0, 1])!
    ctx.drawRadialGradient(grad, startCenter: CGPoint(x: s*0.5, y: s*0.6), startRadius: 0,
                           endCenter: CGPoint(x: s*0.5, y: s*0.5), endRadius: s*0.7, options: [])

    // Faint scan lines.
    ctx.setStrokeColor(CGColor(red: 0.91, green: 0.72, blue: 0.29, alpha: 0.05))
    ctx.setLineWidth(1)
    var y: CGFloat = inset
    while y < s - inset { ctx.move(to: CGPoint(x: inset, y: y)); ctx.addLine(to: CGPoint(x: s-inset, y: y)); y += s*0.03 }
    ctx.strokePath()

    let cx = s*0.5, cy = s*0.5
    let amber = CGColor(red: 0.91, green: 0.72, blue: 0.29, alpha: 1)

    // Eye almond outline.
    let w = s*0.34, h = s*0.20
    let eye = CGMutablePath()
    eye.move(to: CGPoint(x: cx - w, y: cy))
    eye.addQuadCurve(to: CGPoint(x: cx + w, y: cy), control: CGPoint(x: cx, y: cy + h))
    eye.addQuadCurve(to: CGPoint(x: cx - w, y: cy), control: CGPoint(x: cx, y: cy - h))
    ctx.setShadow(offset: .zero, blur: s*0.04, color: amber)
    ctx.addPath(eye); ctx.setStrokeColor(amber); ctx.setLineWidth(s*0.018); ctx.strokePath()
    ctx.setShadow(offset: .zero, blur: 0, color: nil)

    // Iris ring + pupil.
    let irisR = s*0.115
    ctx.setStrokeColor(amber); ctx.setLineWidth(s*0.02)
    ctx.strokeEllipse(in: CGRect(x: cx-irisR, y: cy-irisR, width: irisR*2, height: irisR*2))
    ctx.setFillColor(amber)
    let pr = s*0.045
    ctx.fillEllipse(in: CGRect(x: cx-pr, y: cy-pr, width: pr*2, height: pr*2))
    // Teal glint.
    ctx.setFillColor(CGColor(red: 0.25, green: 0.72, blue: 0.69, alpha: 1))
    let gr = s*0.016
    ctx.fillEllipse(in: CGRect(x: cx+pr*0.2, y: cy+pr*0.3, width: gr*2, height: gr*2))

    img.unlockFocus()
    return img
}

func png(_ img: NSImage, _ px: Int) -> Data {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px,
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    rep.size = NSSize(width: px, height: px)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    img.draw(in: NSRect(x: 0, y: 0, width: px, height: px))
    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

let iconset = CommandLine.arguments[1]
try? FileManager.default.createDirectory(atPath: iconset, withIntermediateDirectories: true)
let sizes: [(Int, String)] = [(16,"16x16"),(32,"16x16@2x"),(32,"32x32"),(64,"32x32@2x"),
    (128,"128x128"),(256,"128x128@2x"),(256,"256x256"),(512,"256x256@2x"),
    (512,"512x512"),(1024,"512x512@2x")]
for (px, name) in sizes {
    let img = render(CGFloat(px))
    let data = png(img, px)
    try! data.write(to: URL(fileURLWithPath: "\(iconset)/icon_\(name).png"))
}
print("wrote iconset to \(iconset)")
