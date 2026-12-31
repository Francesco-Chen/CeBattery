import AppKit
import CoreGraphics

guard CommandLine.arguments.count >= 3 else {
    print("Usage: swift scripts/crop_apple_icon.swift <input-image-path> <output-png-path>")
    exit(1)
}

let inputPath = CommandLine.arguments[1]
let outputPath = CommandLine.arguments[2]

guard let inputImage = NSImage(contentsOfFile: inputPath) else {
    print("Cannot load input image: \(inputPath)")
    exit(1)
}

let canvasSize = CGSize(width: 1024, height: 1024)
let iconSize: CGFloat = 824.0
let margin: CGFloat = (1024.0 - iconSize) / 2.0 // 100.0 px
let cornerRadius: CGFloat = 185.4 // Apple HIG standard continuous curvature for 824px icon

let rep = NSBitmapImageRep(
    bitmapDataPlanes: nil,
    pixelsWide: 1024,
    pixelsHigh: 1024,
    bitsPerSample: 8,
    samplesPerPixel: 4,
    hasAlpha: true,
    isPlanar: false,
    colorSpaceName: .deviceRGB,
    bytesPerRow: 0,
    bitsPerPixel: 0
)!

NSGraphicsContext.saveGraphicsState()
let context = NSGraphicsContext(bitmapImageRep: rep)!
NSGraphicsContext.current = context
let cgContext = context.cgContext

// 1. 透明背景
cgContext.clear(CGRect(origin: .zero, size: canvasSize))

// 2. 绘制 Apple HIG 标准拟物环境光阴影 (macOS Drop Shadow)
let iconRect = CGRect(x: margin, y: margin, width: iconSize, height: iconSize)
let squirclePath = CGPath(
    roundedRect: iconRect,
    cornerWidth: cornerRadius,
    cornerHeight: cornerRadius,
    transform: nil
)

cgContext.saveGState()
cgContext.setShadow(
    offset: CGSize(width: 0, height: -10),
    blur: 26.0,
    color: NSColor.black.withAlphaComponent(0.26).cgColor
)
cgContext.addPath(squirclePath)
cgContext.setFillColor(NSColor.black.cgColor)
cgContext.fillPath()
cgContext.restoreGState()

// 3. 裁剪进入 Apple 标准圆角 Squircle
cgContext.saveGState()
cgContext.addPath(squirclePath)
cgContext.clip()

// 4. 将无边框原画以 100% 满版绘制进该 squircle 中
if let cgImg = inputImage.cgImage(forProposedRect: nil, context: nil, hints: nil) {
    cgContext.draw(cgImg, in: iconRect)
}

// 5. 叠加 Apple 规范内发光微边 (Subtle Inner Bevel Highlight)
cgContext.setLineWidth(2.0)
cgContext.setStrokeColor(NSColor.white.withAlphaComponent(0.28).cgColor)
cgContext.addPath(squirclePath)
cgContext.strokePath()

cgContext.restoreGState()

NSGraphicsContext.restoreGraphicsState()

if let pngData = rep.representation(using: .png, properties: [:]) {
    do {
        try pngData.write(to: URL(fileURLWithPath: outputPath))
        print("Apple HIG icon generated: \(outputPath)")
    } catch {
        print("Failed to write PNG: \(error)")
        exit(1)
    }
} else {
    print("PNG encoding failed")
    exit(1)
}
