#!/usr/bin/env swift
//
//  generate-promo-images.swift
//  Tendril Habits — App Store promotional image generator
//
//  Renders brand-consistent 1024x1024 PNG promotional images for the
//  Annual + Monthly premium tiers. Uses pure CoreGraphics + ImageIO —
//  no SwiftUI or UIKit, so it runs as a plain command-line Swift script.
//
//  Design language:
//  - Cream background (#FDFBF7) with a soft radial green (#72A170) bloom
//  - Ink-wash enso circle at ~70% size (zen motif, incomplete arc)
//  - Centered subject:
//      • Annual  → 8-point golden bloom (#F3CA5B → #E8A93B gradient)
//      • Monthly → Two-leaf green sprout (#72A170 / #4E7A4B)
//  - Soft drop shadow under the subject
//  - No text, no logos (Apple guidance for App Store promo imagery)
//
//  Run:  swift scripts/generate-promo-images.swift
//  Out:  assets/promo/annual-1024.png + assets/promo/monthly-1024.png
//
//  Standalone CLI renderer, not production app code. Writes progress lines
//  directly to stdout via FileHandle to comply with the project logging
//  policy enforced in app targets.
//

import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

// MARK: - Stdout helper (CLI-only, not linked into the app)

private let stdout = FileHandle.standardOutput
private let stderr = FileHandle.standardError

private func say(_ message: String) {
    if let data = (message + "\n").data(using: .utf8) {
        stdout.write(data)
    }
}

private func die(_ message: String) -> Never {
    if let data = ("✗ " + message + "\n").data(using: .utf8) {
        stderr.write(data)
    }
    exit(1)
}

// MARK: - Color helpers

private func rgb(_ r: Double, _ g: Double, _ b: Double, _ a: Double = 1) -> CGColor {
    CGColor(red: r / 255.0, green: g / 255.0, blue: b / 255.0, alpha: a)
}

// Tendril brand palette
private let tendrilGreen = rgb(114, 161, 112)
private let tendrilGreenDark = rgb(78, 122, 75)
private let tendrilGreenSoft = rgb(130, 180, 128)
private let cream = rgb(253, 251, 247)
private let goldLight = rgb(243, 202, 91)
private let goldDeep = rgb(232, 169, 59)
private let inkShadow = rgb(0, 0, 0, 0.08)

// MARK: - Tier

enum Tier: String {
    case annual, monthly
}

// MARK: - Context factory

private func makeContext(size: CGFloat) -> CGContext? {
    let width = Int(size)
    let height = Int(size)
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    // noneSkipLast = 4-channel buffer where the alpha slot is ignored,
    // producing an opaque RGB PNG. Apple's App Store promotional image
    // guidance prefers opaque imagery without an alpha channel.
    return CGContext(
        data: nil,
        width: width,
        height: height,
        bitsPerComponent: 8,
        bytesPerRow: width * 4,
        space: colorSpace,
        bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
    )
}

// MARK: - Background

private func drawBackground(ctx: CGContext, size: CGFloat) {
    ctx.setFillColor(cream)
    ctx.fill(CGRect(x: 0, y: 0, width: size, height: size))

    let center = CGPoint(x: size / 2, y: size / 2)
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    let colors = [
        rgb(114, 161, 112, 0.28),
        rgb(253, 251, 247, 0.00),
    ] as CFArray
    let locations: [CGFloat] = [0, 1]
    guard let gradient = CGGradient(colorsSpace: colorSpace, colors: colors, locations: locations) else { return }
    ctx.drawRadialGradient(
        gradient,
        startCenter: center,
        startRadius: 0,
        endCenter: center,
        endRadius: size * 0.72,
        options: []
    )
}

// MARK: - Enso ink-wash motif

private func drawEnso(ctx: CGContext, size: CGFloat) {
    let center = CGPoint(x: size / 2, y: size / 2)
    let radius = size * 0.36

    ctx.saveGState()
    defer { ctx.restoreGState() }

    ctx.setStrokeColor(rgb(114, 161, 112, 0.18))
    ctx.setLineWidth(48)
    ctx.setLineCap(.round)

    // Traditional enso: incomplete arc with a deliberate gap at ~315°.
    ctx.addArc(
        center: center,
        radius: radius,
        startAngle: .pi * 0.25,
        endAngle: .pi * 2.15,
        clockwise: false
    )
    ctx.strokePath()
}

// MARK: - Annual bloom (8-point golden burst)

private func drawAnnualBloom(ctx: CGContext, size: CGFloat) {
    let center = CGPoint(x: size / 2, y: size / 2)
    let petalCount = 8
    let petalLength: CGFloat = size * 0.24
    let petalHalfWidth: CGFloat = size * 0.055

    // Drop shadow pass
    ctx.saveGState()
    ctx.translateBy(x: center.x, y: center.y + 10)
    ctx.setFillColor(inkShadow)
    for i in 0 ..< petalCount {
        let angle = CGFloat(i) * (2 * .pi / CGFloat(petalCount))
        ctx.saveGState()
        ctx.rotate(by: angle)
        let path = petalPath(length: petalLength, halfWidth: petalHalfWidth)
        ctx.addPath(path)
        ctx.fillPath()
        ctx.restoreGState()
    }
    ctx.restoreGState()

    // Gold petal pass with per-petal linear gradient
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    let petalColors = [goldLight, goldDeep] as CFArray
    guard let petalGradient = CGGradient(colorsSpace: colorSpace, colors: petalColors, locations: [0, 1]) else { return }

    ctx.saveGState()
    ctx.translateBy(x: center.x, y: center.y)
    for i in 0 ..< petalCount {
        let angle = CGFloat(i) * (2 * .pi / CGFloat(petalCount))
        ctx.saveGState()
        ctx.rotate(by: angle)
        let path = petalPath(length: petalLength, halfWidth: petalHalfWidth)
        ctx.addPath(path)
        ctx.clip()
        ctx.drawLinearGradient(
            petalGradient,
            start: .zero,
            end: CGPoint(x: 0, y: petalLength),
            options: []
        )
        ctx.restoreGState()
    }
    ctx.restoreGState()

    // Inner core disc
    let coreRadius: CGFloat = size * 0.055
    ctx.saveGState()
    ctx.setFillColor(goldDeep)
    ctx.fillEllipse(in: CGRect(
        x: center.x - coreRadius,
        y: center.y - coreRadius,
        width: coreRadius * 2,
        height: coreRadius * 2
    ))

    // Highlight dot on the core
    ctx.setFillColor(rgb(255, 244, 200, 0.7))
    let highlight = coreRadius * 0.45
    ctx.fillEllipse(in: CGRect(
        x: center.x - highlight - coreRadius * 0.25,
        y: center.y - highlight + coreRadius * 0.2,
        width: highlight * 2,
        height: highlight * 2
    ))
    ctx.restoreGState()
}

private func petalPath(length: CGFloat, halfWidth: CGFloat) -> CGPath {
    let path = CGMutablePath()
    path.move(to: .zero)
    path.addQuadCurve(
        to: CGPoint(x: 0, y: length),
        control: CGPoint(x: halfWidth, y: length * 0.55)
    )
    path.addQuadCurve(
        to: .zero,
        control: CGPoint(x: -halfWidth, y: length * 0.55)
    )
    path.closeSubpath()
    return path
}

// MARK: - Monthly sprout (two-leaf)

private func drawMonthlySprout(ctx: CGContext, size: CGFloat) {
    let center = CGPoint(x: size / 2, y: size / 2)
    let baseY = center.y + size * 0.10
    let stemTop = CGPoint(x: center.x, y: baseY - size * 0.24)

    // Drop shadow under the sprout (stem + leaf silhouettes)
    ctx.saveGState()
    ctx.translateBy(x: 0, y: 10)
    ctx.setFillColor(inkShadow)
    ctx.setStrokeColor(inkShadow)
    ctx.setLineWidth(22)
    ctx.setLineCap(.round)
    ctx.move(to: CGPoint(x: center.x, y: baseY))
    ctx.addLine(to: stemTop)
    ctx.strokePath()

    let leftLeafCenter = CGPoint(x: center.x - size * 0.08, y: baseY - size * 0.17)
    let rightLeafCenter = CGPoint(x: center.x + size * 0.08, y: baseY - size * 0.20)
    ctx.fillEllipse(in: CGRect(
        x: leftLeafCenter.x - size * 0.075,
        y: leftLeafCenter.y - size * 0.045,
        width: size * 0.15,
        height: size * 0.09
    ))
    ctx.fillEllipse(in: CGRect(
        x: rightLeafCenter.x - size * 0.075,
        y: rightLeafCenter.y - size * 0.045,
        width: size * 0.15,
        height: size * 0.09
    ))
    ctx.restoreGState()

    // Stem
    ctx.saveGState()
    ctx.setStrokeColor(tendrilGreenDark)
    ctx.setLineWidth(22)
    ctx.setLineCap(.round)
    ctx.move(to: CGPoint(x: center.x, y: baseY))
    ctx.addLine(to: stemTop)
    ctx.strokePath()
    ctx.restoreGState()

    // Left leaf path (dark-green gradient)
    let leftPath = CGMutablePath()
    leftPath.move(to: stemTop)
    leftPath.addQuadCurve(
        to: CGPoint(x: center.x - size * 0.14, y: baseY - size * 0.08),
        control: CGPoint(x: center.x - size * 0.17, y: baseY - size * 0.24)
    )
    leftPath.addQuadCurve(
        to: stemTop,
        control: CGPoint(x: center.x - size * 0.02, y: baseY - size * 0.13)
    )
    leftPath.closeSubpath()

    // Right leaf path (light-green gradient)
    let rightPath = CGMutablePath()
    rightPath.move(to: stemTop)
    rightPath.addQuadCurve(
        to: CGPoint(x: center.x + size * 0.14, y: baseY - size * 0.13),
        control: CGPoint(x: center.x + size * 0.19, y: baseY - size * 0.26)
    )
    rightPath.addQuadCurve(
        to: stemTop,
        control: CGPoint(x: center.x + size * 0.03, y: baseY - size * 0.18)
    )
    rightPath.closeSubpath()

    let colorSpace = CGColorSpaceCreateDeviceRGB()
    let leftColors = [tendrilGreen, tendrilGreenDark] as CFArray
    let rightColors = [tendrilGreenSoft, tendrilGreen] as CFArray
    guard
        let leftGradient = CGGradient(colorsSpace: colorSpace, colors: leftColors, locations: [0, 1]),
        let rightGradient = CGGradient(colorsSpace: colorSpace, colors: rightColors, locations: [0, 1])
    else { return }

    ctx.saveGState()
    ctx.addPath(leftPath)
    ctx.clip()
    ctx.drawLinearGradient(
        leftGradient,
        start: stemTop,
        end: CGPoint(x: center.x - size * 0.14, y: baseY - size * 0.08),
        options: []
    )
    ctx.restoreGState()

    ctx.saveGState()
    ctx.addPath(rightPath)
    ctx.clip()
    ctx.drawLinearGradient(
        rightGradient,
        start: stemTop,
        end: CGPoint(x: center.x + size * 0.14, y: baseY - size * 0.13),
        options: []
    )
    ctx.restoreGState()

    // Tiny dew highlight on the right leaf tip
    ctx.saveGState()
    ctx.setFillColor(rgb(200, 230, 198, 0.85))
    let beadR: CGFloat = size * 0.008
    ctx.fillEllipse(in: CGRect(
        x: center.x + size * 0.09 - beadR,
        y: baseY - size * 0.18 - beadR,
        width: beadR * 2,
        height: beadR * 2
    ))
    ctx.restoreGState()
}

// MARK: - Render + save

private func render(tier: Tier, to path: String) throws {
    let size: CGFloat = 1024
    guard let ctx = makeContext(size: size) else {
        throw NSError(domain: "PromoGen", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to create CGContext"])
    }

    drawBackground(ctx: ctx, size: size)
    drawEnso(ctx: ctx, size: size)

    switch tier {
    case .annual:
        drawAnnualBloom(ctx: ctx, size: size)
    case .monthly:
        drawMonthlySprout(ctx: ctx, size: size)
    }

    guard let image = ctx.makeImage() else {
        throw NSError(domain: "PromoGen", code: 2, userInfo: [NSLocalizedDescriptionKey: "Failed to create CGImage"])
    }

    let url = URL(fileURLWithPath: path)
    guard
        let destination = CGImageDestinationCreateWithURL(
            url as CFURL,
            UTType.png.identifier as CFString,
            1,
            nil
        )
    else {
        throw NSError(domain: "PromoGen", code: 3, userInfo: [NSLocalizedDescriptionKey: "Failed to create image destination"])
    }

    CGImageDestinationAddImage(destination, image, nil)
    if !CGImageDestinationFinalize(destination) {
        throw NSError(domain: "PromoGen", code: 4, userInfo: [NSLocalizedDescriptionKey: "Failed to finalize PNG"])
    }
}

// MARK: - Main

let outputDir = "/Users/ufuk/IOS/Tendril/assets/promo"

do {
    try FileManager.default.createDirectory(
        atPath: outputDir,
        withIntermediateDirectories: true
    )

    let annualPath = "\(outputDir)/annual-1024.png"
    let monthlyPath = "\(outputDir)/monthly-1024.png"

    try render(tier: .annual, to: annualPath)
    say("✓ Annual → \(annualPath)")

    try render(tier: .monthly, to: monthlyPath)
    say("✓ Monthly → \(monthlyPath)")
} catch {
    die("Render failed: \(error.localizedDescription)")
}
