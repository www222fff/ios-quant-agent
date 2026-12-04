#!/usr/bin/env swift

import AppKit
import CoreGraphics
import Foundation

struct CardBar: Decodable {
    let label: String
    let value: Double
    let display: String?
}

struct CardSpec: Decodable {
    let category: String?
    let authorLine: String?
    let title: String?
    let metricLabel: String?
    let metricValue: String?
    let metricDelta: String?
    let takeaway: String?
    let bars: [CardBar]?
    let accentTheme: String? // "cyan", "emerald", "amber", "violet"
}

func colorHex(_ hex: UInt32, alpha: CGFloat = 1.0) -> NSColor {
    let r = CGFloat((hex >> 16) & 0xFF) / 255.0
    let g = CGFloat((hex >> 8) & 0xFF) / 255.0
    let b = CGFloat(hex & 0xFF) / 255.0
    return NSColor(srgbRed: r, green: g, blue: b, alpha: alpha)
}

let args = CommandLine.arguments
guard args.count >= 3 else {
    fputs("Usage: render-analyst-card.swift <input.json> <output.png>\n", stderr)
    exit(1)
}

let jsonData = try Data(contentsOf: URL(fileURLWithPath: args[1]))
let spec = try JSONDecoder().decode(CardSpec.self, from: jsonData)
let outPath = args[2]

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
) else {
    exit(1)
}

NSGraphicsContext.saveGraphicsState()
guard let ctx = NSGraphicsContext(bitmapImageRep: rep) else { exit(1) }
NSGraphicsContext.current = ctx
let cg = ctx.cgContext

// Theme colors
let theme = (spec.accentTheme ?? "cyan").lowercased()
let accentColor: NSColor
let accentSoft: NSColor
switch theme {
case "emerald":
    accentColor = colorHex(0x10B981)
    accentSoft = colorHex(0x10B981, alpha: 0.18)
case "amber":
    accentColor = colorHex(0xF59E0B)
    accentSoft = colorHex(0xF59E0B, alpha: 0.18)
case "violet":
    accentColor = colorHex(0x8B5CF6)
    accentSoft = colorHex(0x8B5CF6, alpha: 0.18)
default:
    accentColor = colorHex(0x38BDF8)
    accentSoft = colorHex(0x38BDF8, alpha: 0.18)
}

// 1) Deep slate background gradient (#090D16 -> #111827)
let bgColors = [colorHex(0x090D16).cgColor, colorHex(0x111827).cgColor] as CFArray
if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: bgColors, locations: [0.0, 1.0]) {
    cg.drawLinearGradient(grad, start: CGPoint(x: 0, y: CGFloat(height)), end: CGPoint(x: CGFloat(width), y: 0), options: [])
}

// Subtle grid lines
cg.setStrokeColor(colorHex(0x1E293B, alpha: 0.55).cgColor)
cg.setLineWidth(1.0)
for x in stride(from: 60, to: width, by: 60) {
    cg.move(to: CGPoint(x: x, y: 0))
    cg.addLine(to: CGPoint(x: x, y: height))
}
for y in stride(from: 60, to: height, by: 60) {
    cg.move(to: CGPoint(x: 0, y: y))
    cg.addLine(to: CGPoint(x: width, y: y))
}
cg.strokePath()

// Card frame border
let cardRect = NSRect(x: 42, y: 42, width: width - 84, height: height - 84)
let cardPath = NSBezierPath(roundedRect: cardRect, xRadius: 22, yRadius: 22)
colorHex(0x0F172A, alpha: 0.88).setFill()
cardPath.fill()
colorHex(0x334155, alpha: 0.7).setStroke()
cardPath.lineWidth = 1.5
cardPath.stroke()

// Top accent bar inside card
let topBarRect = NSRect(x: 78, y: height - 102, width: 14, height: 14)
let topDot = NSBezierPath(ovalIn: topBarRect)
accentColor.setFill()
topDot.fill()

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

// Header Category & Author Line
let catText = (spec.category ?? "AI INFRA & MARKET RESEARCH").uppercased()
drawText(
    catText,
    rect: NSRect(x: 104, y: height - 110, width: 620, height: 28),
    font: NSFont.monospacedSystemFont(ofSize: 15, weight: .semibold),
    color: accentColor
)
drawText(
    spec.authorLine ?? "QUANT RESEARCH DESK",
    rect: NSRect(x: width - 480, y: height - 110, width: 400, height: 28),
    font: NSFont.monospacedSystemFont(ofSize: 14, weight: .medium),
    color: colorHex(0x94A3B8),
    align: .right
)

// Headline Title
let titleText = spec.title ?? "Marginal Inference Cost vs. Effective Cluster Utilization"
drawText(
    titleText,
    rect: NSRect(x: 78, y: height - 195, width: width - 156, height: 74),
    font: NSFont.systemFont(ofSize: 31, weight: .bold),
    color: colorHex(0xF8FAFC)
)

// Left Metric Box
let metricBox = NSRect(x: 78, y: 205, width: 360, height: 245)
let metricPath = NSBezierPath(roundedRect: metricBox, xRadius: 16, yRadius: 16)
colorHex(0x1E293B, alpha: 0.65).setFill()
metricPath.fill()
accentSoft.setStroke()
metricPath.lineWidth = 1.5
metricPath.stroke()

drawText(
    (spec.metricLabel ?? "KEY BENCHMARK METRIC").uppercased(),
    rect: NSRect(x: 104, y: 392, width: 310, height: 26),
    font: NSFont.monospacedSystemFont(ofSize: 14, weight: .semibold),
    color: colorHex(0x94A3B8)
)

drawText(
    spec.metricValue ?? "38.4%",
    rect: NSRect(x: 104, y: 295, width: 310, height: 82),
    font: NSFont.monospacedDigitSystemFont(ofSize: 60, weight: .bold),
    color: colorHex(0xF8FAFC)
)

let deltaBox = NSRect(x: 104, y: 226, width: 312, height: 48)
let deltaPath = NSBezierPath(roundedRect: deltaBox, xRadius: 8, yRadius: 8)
accentSoft.setFill()
deltaPath.fill()
drawText(
    spec.metricDelta ?? "Bottleneck: Memory BW & Power",
    rect: NSRect(x: 114, y: 230, width: 292, height: 40),
    font: NSFont.monospacedSystemFont(ofSize: 13, weight: .semibold),
    color: accentColor
)

// Right Horizontal Bars Chart Box
let chartBox = NSRect(x: 468, y: 205, width: 654, height: 245)
let chartPath = NSBezierPath(roundedRect: chartBox, xRadius: 16, yRadius: 16)
colorHex(0x1E293B, alpha: 0.45).setFill()
chartPath.fill()

let defaultBars = [
    CardBar(label: "Compute FLOPs Spec", value: 92, display: "92%"),
    CardBar(label: "HBM Memory Bandwidth", value: 64, display: "64%"),
    CardBar(label: "Interconnect / Network", value: 51, display: "51%"),
    CardBar(label: "Realized ROI Duty Cycle", value: 38, display: "38%")
]
let bars = (spec.bars?.isEmpty == false) ? Array((spec.bars ?? defaultBars).prefix(4)) : defaultBars
let maxVal = max(1.0, bars.map { $0.value }.max() ?? 100.0)

for (idx, bar) in bars.enumerated() {
    let rowY = 392 - CGFloat(idx) * 50
    drawText(
        bar.label,
        rect: NSRect(x: 494, y: rowY, width: 220, height: 26),
        font: NSFont.systemFont(ofSize: 16, weight: .medium),
        color: colorHex(0xE2E8F0)
    )
    let trackRect = NSRect(x: 720, y: rowY + 5, width: 300, height: 18)
    let trackPath = NSBezierPath(roundedRect: trackRect, xRadius: 6, yRadius: 6)
    colorHex(0x0F172A, alpha: 0.9).setFill()
    trackPath.fill()

    let ratio = CGFloat(max(0.08, min(1.0, bar.value / maxVal)))
    let fillRect = NSRect(x: 720, y: rowY + 5, width: 300 * ratio, height: 18)
    let fillPath = NSBezierPath(roundedRect: fillRect, xRadius: 6, yRadius: 6)
    accentColor.setFill()
    fillPath.fill()

    let valStr = bar.display ?? String(format: "%.0f", bar.value)
    drawText(
        valStr,
        rect: NSRect(x: 1030, y: rowY, width: 72, height: 26),
        font: NSFont.monospacedDigitSystemFont(ofSize: 15, weight: .bold),
        color: accentColor,
        align: .right
    )
}

// Bottom Takeaway Strip
let footerBox = NSRect(x: 78, y: 78, width: width - 156, height: 96)
let footerPath = NSBezierPath(roundedRect: footerBox, xRadius: 14, yRadius: 14)
colorHex(0x1E293B, alpha: 0.55).setFill()
footerPath.fill()

drawText(
    "ANALYST TAKEAWAY",
    rect: NSRect(x: 104, y: 138, width: 300, height: 22),
    font: NSFont.monospacedSystemFont(ofSize: 12, weight: .bold),
    color: accentColor
)
drawText(
    spec.takeaway ?? "Hardware capex scales linearly, but realized utilization is still gated by memory bandwidth and power delivery.",
    rect: NSRect(x: 104, y: 88, width: width - 208, height: 48),
    font: NSFont.systemFont(ofSize: 18, weight: .medium),
    color: colorHex(0xE2E8F0)
)

NSGraphicsContext.restoreGraphicsState()

guard let pngData = rep.representation(using: .png, properties: [:]) else {
    exit(1)
}
try pngData.write(to: URL(fileURLWithPath: outPath))
print("OK:\(outPath)")
