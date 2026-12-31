import AppKit
import CoreGraphics
import Foundation

let width: CGFloat = 660
let height: CGFloat = 400

func renderBackground(scale: CGFloat, outputPath: String) {
    let pixelW = Int(width * scale)
    let pixelH = Int(height * scale)

    guard let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: pixelW,
        pixelsHigh: pixelH,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    ) else {
        fputs("Failed to create bitmap representation\n", stderr)
        exit(1)
    }
    rep.size = NSSize(width: width, height: height)

    guard let nsCtx = NSGraphicsContext(bitmapImageRep: rep) else {
        fputs("Failed to create graphics context\n", stderr)
        exit(1)
    }

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = nsCtx
    let ctx = nsCtx.cgContext
    let colorSpace = CGColorSpaceCreateDeviceRGB()

    // 1. Soft medium-lavender gradient (legible in both Light & Dark Finder modes)
    let gradColors = [
        NSColor(calibratedRed: 0.553, green: 0.494, blue: 0.761, alpha: 1.0).cgColor, // #8D7EC2
        NSColor(calibratedRed: 0.490, green: 0.455, blue: 0.725, alpha: 1.0).cgColor, // #7D74B9
        NSColor(calibratedRed: 0.537, green: 0.514, blue: 0.784, alpha: 1.0).cgColor  // #8983C8
    ] as CFArray
    let locations: [CGFloat] = [0.0, 0.52, 1.0]
    if let gradient = CGGradient(colorsSpace: colorSpace, colors: gradColors, locations: locations) {
        ctx.drawLinearGradient(
            gradient,
            start: CGPoint(x: 0, y: height),
            end: CGPoint(x: width, y: 0),
            options: []
        )
    }

    // 2. Soft ambient radial glow orbs in corners
    func drawGlow(center: CGPoint, radius: CGFloat, color: NSColor) {
        let colors = [color.cgColor, color.withAlphaComponent(0.0).cgColor] as CFArray
        if let g = CGGradient(colorsSpace: colorSpace, colors: colors, locations: [0.0, 1.0]) {
            ctx.drawRadialGradient(g, startCenter: center, startRadius: 0, endCenter: center, endRadius: radius, options: [])
        }
    }
    drawGlow(center: CGPoint(x: 110, y: 340), radius: 260, color: NSColor(calibratedRed: 0.80, green: 0.68, blue: 1.0, alpha: 0.34))
    drawGlow(center: CGPoint(x: 560, y: 70), radius: 270, color: NSColor(calibratedRed: 0.56, green: 0.66, blue: 1.0, alpha: 0.30))
    drawGlow(center: CGPoint(x: 330, y: 205), radius: 190, color: NSColor(calibratedRed: 0.96, green: 0.92, blue: 1.0, alpha: 0.16))

    // 3. Top subtle frosted divider glow line
    let topBorder = CGPath(roundedRect: CGRect(x: 24, y: height - 20, width: width - 48, height: 1), cornerWidth: 0.5, cornerHeight: 0.5, transform: nil)
    ctx.saveGState()
    ctx.addPath(topBorder)
    ctx.setFillColor(NSColor.white.withAlphaComponent(0.14).cgColor)
    ctx.fillPath()
    ctx.restoreGState()

    // 4. Frosted drop pads matching Finder icon_locations: (180, 195) and (480, 195)
    //    CoreGraphics Y = height - finderY = 400 - 195 = 205
    func drawDropPad(center: CGPoint) {
        let padSize: CGFloat = 144
        let rect = CGRect(
            x: center.x - padSize / 2,
            y: center.y - padSize / 2,
            width: padSize,
            height: padSize
        )
        let path = CGPath(roundedRect: rect, cornerWidth: 26, cornerHeight: 26, transform: nil)

        // Soft outer shadow/glow
        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: -4), blur: 18, color: NSColor.black.withAlphaComponent(0.16).cgColor)
        ctx.addPath(path)
        ctx.setFillColor(NSColor.white.withAlphaComponent(0.14).cgColor)
        ctx.fillPath()
        ctx.restoreGState()

        // Inner frosted rim highlight
        ctx.saveGState()
        ctx.addPath(path)
        ctx.setStrokeColor(NSColor.white.withAlphaComponent(0.36).cgColor)
        ctx.setLineWidth(1.5)
        ctx.strokePath()
        ctx.restoreGState()
    }

    drawDropPad(center: CGPoint(x: 180, y: 205))
    drawDropPad(center: CGPoint(x: 480, y: 205))

    // 5. Glowing drag-and-drop arrow from x=278 to x=382 centered at y=205
    ctx.saveGState()
    ctx.setShadow(offset: .zero, blur: 10, color: NSColor.white.withAlphaComponent(0.45).cgColor)
    ctx.setStrokeColor(NSColor.white.withAlphaComponent(0.92).cgColor)
    ctx.setLineCap(.round)
    ctx.setLineJoin(.round)

    // Subtle trailing dashed dots + solid glowing shaft
    ctx.setLineWidth(4.0)
    ctx.move(to: CGPoint(x: 278, y: 205))
    ctx.addLine(to: CGPoint(x: 280, y: 205))
    ctx.strokePath()

    ctx.move(to: CGPoint(x: 292, y: 205))
    ctx.addLine(to: CGPoint(x: 296, y: 205))
    ctx.strokePath()

    ctx.setLineWidth(4.2)
    ctx.move(to: CGPoint(x: 310, y: 205))
    ctx.addLine(to: CGPoint(x: 376, y: 205))
    ctx.strokePath()

    // Chevron arrowhead pointing right
    ctx.setLineWidth(4.4)
    ctx.move(to: CGPoint(x: 360, y: 221))
    ctx.addLine(to: CGPoint(x: 378, y: 205))
    ctx.addLine(to: CGPoint(x: 360, y: 189))
    ctx.strokePath()
    ctx.restoreGState()

    // Helper for centered shadowed text
    func drawCenteredText(_ text: String, centerY: CGFloat, font: NSFont, color: NSColor, shadowAlpha: CGFloat = 0.25, kern: CGFloat = 0.0) {
        let shadow = NSShadow()
        shadow.shadowOffset = NSSize(width: 0, height: -1.5)
        shadow.shadowBlurRadius = 6
        shadow.shadowColor = NSColor.black.withAlphaComponent(shadowAlpha)

        let attrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: color,
            .shadow: shadow,
            .kern: kern
        ]
        let attrStr = NSAttributedString(string: text, attributes: attrs)
        let size = attrStr.size()
        let drawPoint = NSPoint(x: (width - size.width) / 2, y: centerY - size.height / 2)
        attrStr.draw(at: drawPoint)
    }

    // 6. Top centered header title: CeBattery · 测灵石
    drawCenteredText(
        "CeBattery · 测灵石",
        centerY: 344,
        font: NSFont.systemFont(ofSize: 23, weight: .semibold),
        color: NSColor.white.withAlphaComponent(0.96),
        shadowAlpha: 0.24,
        kern: 0.5
    )

    // 7. Bottom frosted pill instruction banner
    let footerText = "Drag CeBattery to Applications  ·  拖拽应用至右侧文件夹安装"
    let footerFont = NSFont.systemFont(ofSize: 12.5, weight: .medium)
    let footerAttrs: [NSAttributedString.Key: Any] = [
        .font: footerFont,
        .foregroundColor: NSColor.white.withAlphaComponent(0.94)
    ]
    let footerSize = NSAttributedString(string: footerText, attributes: footerAttrs).size()
    let pillW = footerSize.width + 34
    let pillH: CGFloat = 30
    let pillCenterY: CGFloat = 46
    let pillRect = CGRect(x: (width - pillW) / 2, y: pillCenterY - pillH / 2, width: pillW, height: pillH)
    let pillPath = CGPath(roundedRect: pillRect, cornerWidth: pillH / 2, cornerHeight: pillH / 2, transform: nil)

    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -2), blur: 10, color: NSColor.black.withAlphaComponent(0.14).cgColor)
    ctx.addPath(pillPath)
    ctx.setFillColor(NSColor.black.withAlphaComponent(0.18).cgColor)
    ctx.fillPath()
    ctx.restoreGState()

    ctx.saveGState()
    ctx.addPath(pillPath)
    ctx.setStrokeColor(NSColor.white.withAlphaComponent(0.28).cgColor)
    ctx.setLineWidth(1.0)
    ctx.strokePath()
    ctx.restoreGState()

    drawCenteredText(
        footerText,
        centerY: pillCenterY,
        font: footerFont,
        color: NSColor.white.withAlphaComponent(0.95),
        shadowAlpha: 0.16
    )

    NSGraphicsContext.restoreGraphicsState()

    guard let pngData = rep.representation(using: .png, properties: [:]) else {
        fputs("Failed to encode PNG\n", stderr)
        exit(1)
    }

    let outURL = URL(fileURLWithPath: outputPath)
    do {
        try FileManager.default.createDirectory(at: outURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try pngData.write(to: outURL)
        print("Generated \(outputPath) (\(pixelW)x\(pixelH))")
    } catch {
        fputs("Failed to write \(outputPath): \(error)\n", stderr)
        exit(1)
    }
}

let outDir = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "Resources"
renderBackground(scale: 1.0, outputPath: "\(outDir)/dmg-background.png")
renderBackground(scale: 2.0, outputPath: "\(outDir)/dmg-background@2x.png")
