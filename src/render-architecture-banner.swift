#!/usr/bin/env swift

import AppKit
import CoreGraphics
import Foundation

func colorHex(_ hex: UInt32, alpha: CGFloat = 1.0) -> NSColor {
    let r = CGFloat((hex >> 16) & 0xFF) / 255.0
    let g = CGFloat((hex >> 8) & 0xFF) / 255.0
    let b = CGFloat(hex & 0xFF) / 255.0
    return NSColor(srgbRed: r, green: g, blue: b, alpha: alpha)
}

let outPath = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "assets/architecture-banner.png"
let width = 1200
let height = 675

guard let rep = NSBitmapImageRep(
    bitmapDataPlanes: nil,
    pixelsWide: width,
    pixelsHigh: height,
    bitsPerSample: 8,
    samplesPerPixel: 4,
    hasAlpha: true,
    isPlanar: false,
    colorSpaceName: .deviceRGB,
    bytesPerRow: 0,
    bitsPerPixel: 0
) else { exit(1) }

NSGraphicsContext.saveGraphicsState()
guard let ctx = NSGraphicsContext(bitmapImageRep: rep) else { exit(1) }
NSGraphicsContext.current = ctx
let cg = ctx.cgContext

// Background gradient
let bgColors = [colorHex(0x060A12).cgColor, colorHex(0x0F172A).cgColor] as CFArray
if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: bgColors, locations: [0.0, 1.0]) {
    cg.drawLinearGradient(grad, start: CGPoint(x: 0, y: CGFloat(height)), end: CGPoint(x: CGFloat(width), y: 0), options: [])
}

// Grid
cg.setStrokeColor(colorHex(0x1E293B, alpha: 0.45).cgColor)
cg.setLineWidth(1.0)
for x in stride(from: 50, to: width, by: 50) {
    cg.move(to: CGPoint(x: x, y: 0))
    cg.addLine(to: CGPoint(x: x, y: height))
}
for y in stride(from: 50, to: height, by: 50) {
    cg.move(to: CGPoint(x: 0, y: y))
    cg.addLine(to: CGPoint(x: width, y: y))
}
cg.strokePath()

func drawBox(_ rect: NSRect, radius: CGFloat = 16, fill: NSColor, stroke: NSColor, lineWidth: CGFloat = 1.5) {
    let p = NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius)
    fill.setFill()
    p.fill()
    stroke.setStroke()
    p.lineWidth = lineWidth
    p.stroke()
}

func drawText(_ text: String, rect: NSRect, font: NSFont, color: NSColor, align: NSTextAlignment = .left) {
    let style = NSMutableParagraphStyle()
    style.alignment = align
    style.lineBreakMode = .byWordWrapping
    let attrs: [NSAttributedString.Key: Any] = [
        .font: font,
        .foregroundColor: color,
        .paragraphStyle: style
    ]
    (text as NSString).draw(in: rect, withAttributes: attrs)
}

// Outer Frame
drawBox(
    NSRect(x: 36, y: 36, width: width - 72, height: height - 72),
    radius: 22,
    fill: colorHex(0x0B1120, alpha: 0.90),
    stroke: colorHex(0x38BDF8, alpha: 0.45),
    lineWidth: 1.5
)

// Header
drawText(
    "⚡ ZERO-CABLE MAC-TO-IPHONE AGENT RUNTIME ARCHITECTURE",
    rect: NSRect(x: 72, y: height - 98, width: 760, height: 26),
    font: NSFont.monospacedSystemFont(ofSize: 15, weight: .bold),
    color: colorHex(0x38BDF8)
)
drawText(
    "@BlockInsight214",
    rect: NSRect(x: width - 420, y: height - 98, width: 348, height: 26),
    font: NSFont.monospacedSystemFont(ofSize: 14, weight: .semibold),
    color: colorHex(0x94A3B8),
    align: .right
)

drawText(
    "Wireless Physical iPhone Orchestration via turbotap + Patched WDA",
    rect: NSRect(x: 72, y: height - 150, width: width - 144, height: 44),
    font: NSFont.systemFont(ofSize: 30, weight: .bold),
    color: colorHex(0xF8FAFC)
)

// Left Column: MacBook Host Node
let leftBox = NSRect(x: 72, y: 215, width: 320, height: 285)
drawBox(leftBox, radius: 16, fill: colorHex(0x111C33, alpha: 0.85), stroke: colorHex(0x38BDF8, alpha: 0.55))
drawText("MACBOOK HOST RUNTIME", rect: NSRect(x: 94, y: 458, width: 276, height: 24), font: NSFont.monospacedSystemFont(ofSize: 13, weight: .bold), color: colorHex(0x38BDF8))
let hostItems = [
    ("1. turbotap Rust Engine", "Single-process flow over keep-alive TCP"),
    ("2. Node.js SSE Server", "60fps real-time code & sim stream (:18899)"),
    ("3. Swift CoreGraphics", "Offscreen 1200x675 PNG chart (<120ms)"),
    ("4. Vision + Tess OCR", "Strip-parallel BLAKE2b cached OCR")
]
for (i, item) in hostItems.enumerated() {
    let y = 408 - CGFloat(i) * 58
    drawBox(NSRect(x: 92, y: y - 16, width: 280, height: 48), radius: 9, fill: colorHex(0x0B1324, alpha: 0.9), stroke: colorHex(0x1E293B, alpha: 0.9), lineWidth: 1.0)
    drawText(item.0, rect: NSRect(x: 104, y: y + 6, width: 256, height: 20), font: NSFont.monospacedSystemFont(ofSize: 13, weight: .bold), color: colorHex(0xF8FAFC))
    drawText(item.1, rect: NSRect(x: 104, y: y - 12, width: 256, height: 18), font: NSFont.systemFont(ofSize: 11.5, weight: .regular), color: colorHex(0x94A3B8))
}

// Center Column: Physical iPhone WDA-Turbo Daemon
let midBox = NSRect(x: 422, y: 215, width: 340, height: 285)
drawBox(midBox, radius: 16, fill: colorHex(0x0D1F22, alpha: 0.85), stroke: colorHex(0x10B981, alpha: 0.6))
drawText("PHYSICAL IPHONE (WIFI 6 · <8ms)", rect: NSRect(x: 444, y: 458, width: 300, height: 24), font: NSFont.monospacedSystemFont(ofSize: 13, weight: .bold), color: colorHex(0x34D399))
let phoneItems = [
    ("/wda/fastLaunch & /unlock", "Direct async testmanagerd XPC wake"),
    ("/wda/fastTap & /fastDrag", "CFRunLoopWakeUp + 1pt zero-momentum stop"),
    ("/wda/setPasteboard (RAM)", "In-memory PNG buffer (Zero Photo Library)"),
    ("HID Keyboard Cmd+V (16)", "Hardware keystroke mounts image in-app")
]
for (i, item) in phoneItems.enumerated() {
    let y = 408 - CGFloat(i) * 58
    drawBox(NSRect(x: 442, y: y - 16, width: 300, height: 48), radius: 9, fill: colorHex(0x071318, alpha: 0.9), stroke: colorHex(0x1E293B, alpha: 0.9), lineWidth: 1.0)
    drawText(item.0, rect: NSRect(x: 454, y: y + 6, width: 276, height: 20), font: NSFont.monospacedSystemFont(ofSize: 13, weight: .bold), color: colorHex(0x34D399))
    drawText(item.1, rect: NSRect(x: 454, y: y - 12, width: 276, height: 18), font: NSFont.systemFont(ofSize: 11.5, weight: .regular), color: colorHex(0x94A3B8))
}

// Right Column: Measured Latency Speedups
let rightBox = NSRect(x: 792, y: 215, width: 336, height: 285)
drawBox(rightBox, radius: 16, fill: colorHex(0x17162B, alpha: 0.85), stroke: colorHex(0x8B5CF6, alpha: 0.55))
drawText("PATCHED WDA vs. STOCK BENCHMARK", rect: NSRect(x: 812, y: 458, width: 296, height: 24), font: NSFont.monospacedSystemFont(ofSize: 12.5, weight: .bold), color: colorHex(0xA78BFA))

let benches: [(String, String, String, CGFloat)] = [
    ("App Launch (/fastLaunch)", "110ms vs 2.2s", "16x Faster", 0.94),
    ("UI Snapshot (/fastUI)", "158ms vs 2.6s", "13x Faster", 0.88),
    ("Screen Grab (/fastShot)", "34ms vs 240ms", "7x Faster", 0.82),
    ("Touch Tap (/fastTap)", "260ms vs 1.2s", "4.5x Faster", 0.75)
]
for (i, b) in benches.enumerated() {
    let y = 412 - CGFloat(i) * 58
    drawText(b.0, rect: NSRect(x: 812, y: y + 10, width: 195, height: 18), font: NSFont.systemFont(ofSize: 12.5, weight: .semibold), color: colorHex(0xE2E8F0))
    drawText(b.2, rect: NSRect(x: 1010, y: y + 10, width: 98, height: 18), font: NSFont.monospacedSystemFont(ofSize: 12, weight: .bold), color: colorHex(0x34D399), align: .right)
    drawBox(NSRect(x: 812, y: y - 10, width: 296, height: 14), radius: 5, fill: colorHex(0x0B0F19, alpha: 0.95), stroke: colorHex(0x1E293B), lineWidth: 1.0)
    let fillW = 296.0 * b.3
    let barPath = NSBezierPath(roundedRect: NSRect(x: 812, y: y - 10, width: fillW, height: 14), xRadius: 5, yRadius: 5)
    colorHex(0x38BDF8).setFill()
    barPath.fill()
    drawText(b.1, rect: NSRect(x: 820, y: y - 11, width: 200, height: 15), font: NSFont.monospacedSystemFont(ofSize: 10, weight: .bold), color: colorHex(0x060A12))
}

// Bottom Pipeline Timeline Strip
let footBox = NSRect(x: 72, y: 72, width: width - 144, height: 112)
drawBox(footBox, radius: 14, fill: colorHex(0x0F172A, alpha: 0.9), stroke: colorHex(0x334155, alpha: 0.8))
drawText("END-TO-END 38s AUTONOMOUS PIPELINE TIMELINE (ZERO CABLES · ZERO HUMAN TOUCH)", rect: NSRect(x: 96, y: 150, width: 900, height: 20), font: NSFont.monospacedSystemFont(ofSize: 12, weight: .bold), color: colorHex(0x38BDF8))

let stages = [
    ("00:00", "Wake iPhone", "Wi-Fi 6 /wda/unlock"),
    ("00:04", "60fps Code HUD", "Node.js SSE Stream"),
    ("00:15", "32k-GPU Sim", "Monte Carlo Backtest"),
    ("00:18", "Chart Render", "Swift CoreGraphics"),
    ("00:24", "RAM + Cmd+V", "HID Pasteboard Sync")
]
for (i, s) in stages.enumerated() {
    let x = 96 + CGFloat(i) * 204
    drawBox(NSRect(x: x, y: 86, width: 190, height: 54), radius: 8, fill: colorHex(0x1E293B, alpha: 0.75), stroke: colorHex(0x38BDF8, alpha: 0.35), lineWidth: 1.0)
    drawText(s.0, rect: NSRect(x: x + 10, y: 116, width: 55, height: 18), font: NSFont.monospacedSystemFont(ofSize: 12, weight: .bold), color: colorHex(0x34D399))
    drawText(s.1, rect: NSRect(x: x + 64, y: 116, width: 120, height: 18), font: NSFont.systemFont(ofSize: 12.5, weight: .bold), color: colorHex(0xF8FAFC))
    drawText(s.2, rect: NSRect(x: x + 10, y: 94, width: 170, height: 16), font: NSFont.monospacedSystemFont(ofSize: 10.5, weight: .regular), color: colorHex(0x94A3B8))
}

NSGraphicsContext.restoreGraphicsState()
guard let pngData = rep.representation(using: .png, properties: [:]) else { exit(1) }
try pngData.write(to: URL(fileURLWithPath: outPath))
print("OK:\(outPath)")
