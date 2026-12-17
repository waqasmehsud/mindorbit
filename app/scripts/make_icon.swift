#!/usr/bin/env swift
// Generate the MindOrbit macOS icon using the geometry in assets/mindorbit.svg.
// Usage: swift app/scripts/make_icon.swift [output.icns]
import AppKit
import CoreGraphics
import Foundation

let outPath = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "app/Resources/AppIcon.icns"

func color(_ hex: UInt32, alpha: CGFloat = 1.0) -> CGColor {
    CGColor(
        colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!,
        components: [
            CGFloat((hex >> 16) & 0xFF) / 255.0,
            CGFloat((hex >> 8) & 0xFF) / 255.0,
            CGFloat(hex & 0xFF) / 255.0,
            alpha,
        ]
    )!
}

func drawIcon(size px: Int) -> NSBitmapImageRep {
    let s = CGFloat(px)
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: px,
        pixelsHigh: px,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    )!
    rep.size = NSSize(width: s, height: s)

    NSGraphicsContext.saveGraphicsState()
    let ctx = NSGraphicsContext(bitmapImageRep: rep)!.cgContext
    let k = s * 0.81 / 128
    ctx.translateBy(x: s * 0.095, y: s * 0.905)
    ctx.scaleBy(x: k, y: -k)
    let rect = CGRect(x: 1, y: 1, width: 126, height: 126)
    ctx.addPath(CGPath(roundedRect: rect, cornerWidth: 29, cornerHeight: 29, transform: nil))
    ctx.clip()
    let space = CGColorSpace(name: CGColorSpace.sRGB)!
    let sky = CGGradient(colorsSpace: space, colors: [color(0x312D72), color(0x171944), color(0x0B1029)] as CFArray,
                         locations: [0, 0.53, 1])!
    ctx.drawLinearGradient(sky, start: .zero, end: CGPoint(x: 128, y: 128), options: [])
    ctx.setLineCap(.round)
    ctx.setLineJoin(.round)
    ctx.setLineWidth(11)
    ctx.setStrokeColor(color(0xF7F9FF))
    ctx.addLines(between: [CGPoint(x: 40, y: 83), CGPoint(x: 40, y: 42), CGPoint(x: 64, y: 68),
                           CGPoint(x: 88, y: 42), CGPoint(x: 88, y: 83)])
    ctx.strokePath()
    let arc = CGMutablePath()
    arc.move(to: CGPoint(x: 25, y: 72))
    arc.addCurve(to: CGPoint(x: 109, y: 43), control1: CGPoint(x: -9, y: 126), control2: CGPoint(x: 106, y: 80))
    ctx.addPath(arc)
    ctx.setLineWidth(13)
    ctx.setStrokeColor(color(0x171944))
    ctx.strokePath()
    ctx.saveGState()
    ctx.addPath(arc)
    ctx.setLineWidth(6)
    ctx.replacePathWithStrokedPath()
    ctx.clip()
    let trail = CGGradient(colorsSpace: space, colors: [color(0xB39CFF), color(0x829CFF), color(0x58F3D7)] as CFArray,
                           locations: [0, 0.48, 1])!
    ctx.drawLinearGradient(trail, start: CGPoint(x: 18, y: 95), end: CGPoint(x: 109, y: 43),
                           options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    ctx.restoreGState()
    ctx.setFillColor(color(0x5EF1DC))
    ctx.fillEllipse(in: CGRect(x: 100, y: 32, width: 16, height: 16))
    NSGraphicsContext.restoreGraphicsState()
    return rep
}

let fm = FileManager.default
let tmpDir = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("Freefall-\(ProcessInfo.processInfo.processIdentifier).iconset")
try? fm.removeItem(at: tmpDir)
try fm.createDirectory(at: tmpDir, withIntermediateDirectories: true)

// iconset names: icon_<pt>x<pt>.png and the 2x variant with an "@2x" suffix.
let specs: [(String, Int)] = [16, 32, 128, 256, 512].flatMap { pt in
    [1, 2].map { scale in ("icon_\(pt)x\(pt)\(scale == 2 ? "@" + "2x" : "").png", pt * scale) }
}

for (name, px) in specs {
    let rep = drawIcon(size: px)
    let data = rep.representation(using: .png, properties: [:])!
    try data.write(to: tmpDir.appendingPathComponent(name))
}

let outURL = URL(fileURLWithPath: outPath)
try fm.createDirectory(at: outURL.deletingLastPathComponent(), withIntermediateDirectories: true)

let proc = Process()
proc.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
proc.arguments = ["-c", "icns", tmpDir.path, "-o", outURL.path]
try proc.run()
proc.waitUntilExit()
guard proc.terminationStatus == 0 else {
    fputs("iconutil failed with status \(proc.terminationStatus)\n", stderr)
    exit(1)
}

// Keep a 512px preview copy only if FREEFALL_ICON_PREVIEW is set.
if let preview = ProcessInfo.processInfo.environment["FREEFALL_ICON_PREVIEW"], !preview.isEmpty {
    try? fm.removeItem(atPath: preview)
    try fm.copyItem(at: tmpDir.appendingPathComponent("icon_512x512.png"), to: URL(fileURLWithPath: preview))
}

try? fm.removeItem(at: tmpDir)
print("wrote \(outURL.path)")
