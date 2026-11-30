#!/usr/bin/env swift
// Generates a native macOS Terminal.app .terminal profile with Catppuccin Mocha
// colors and JetBrainsMono Nerd Font Mono (14pt).

import AppKit
import Foundation

func archiveColor(_ hex: UInt32, alpha: CGFloat = 1.0) -> Data {
    let r = CGFloat((hex >> 16) & 0xFF) / 255.0
    let g = CGFloat((hex >> 8) & 0xFF) / 255.0
    let b = CGFloat(hex & 0xFF) / 255.0
    let color = NSColor(srgbRed: r, green: g, blue: b, alpha: alpha)
    return try! NSKeyedArchiver.archivedData(withRootObject: color, requiringSecureCoding: false)
}

func resolveFont(size: CGFloat) -> NSFont {
    let candidates = [
        "JetBrainsMonoNFM-Regular",
        "JetBrainsMonoNerdFontMono-Regular",
        "JetBrainsMono-Regular",
        "MesloLGS-NF-Regular",
        "SFMono-Regular",
    ]
    for name in candidates {
        if let f = NSFont(name: name, size: size) {
            fputs("Using font: \(f.fontName) (\(size)pt)\n", stderr)
            return f
        }
    }
    return NSFont.monospacedSystemFont(ofSize: size, weight: .regular)
}

let fontData = try! NSKeyedArchiver.archivedData(
    withRootObject: resolveFont(size: 14.0),
    requiringSecureCoding: false
)

let profile: [String: Any] = [
    "name": "Catppuccin Mocha",
    "type": "Window Settings",
    "ProfileCurrentVersion": 2.09,

    // --- Catppuccin Mocha Palette ---
    "BackgroundColor": archiveColor(0x1E1E2E, alpha: 0.94),
    "BackgroundBlur": 0.25,
    "BackgroundBlurInactive": 0.20,
    "BackgroundAlphaInactive": 0.88,
    "TextColor": archiveColor(0xCDD6F4),
    "TextBoldColor": archiveColor(0xCDD6F4),
    "CursorColor": archiveColor(0xF5E0DC),
    "SelectionColor": archiveColor(0x585B70, alpha: 0.70),

    // Standard ANSI (0-7)
    "ANSIBlackColor": archiveColor(0x45475A),
    "ANSIRedColor": archiveColor(0xF38BA8),
    "ANSIGreenColor": archiveColor(0xA6E3A1),
    "ANSIYellowColor": archiveColor(0xF9E2AF),
    "ANSIBlueColor": archiveColor(0x89B4FA),
    "ANSIMagentaColor": archiveColor(0xF5C2E7),
    "ANSICyanColor": archiveColor(0x94E2D5),
    "ANSIWhiteColor": archiveColor(0xBAC2DE),

    // Bright ANSI (8-15)
    "ANSIBrightBlackColor": archiveColor(0x585B70),
    "ANSIBrightRedColor": archiveColor(0xF38BA8),
    "ANSIBrightGreenColor": archiveColor(0xA6E3A1),
    "ANSIBrightYellowColor": archiveColor(0xF9E2AF),
    "ANSIBrightBlueColor": archiveColor(0x89B4FA),
    "ANSIBrightMagentaColor": archiveColor(0xF5C2E7),
    "ANSIBrightCyanColor": archiveColor(0x94E2D5),
    "ANSIBrightWhiteColor": archiveColor(0xA6ADC8),

    // --- Typography & Layout ---
    "Font": fontData,
    "FontAntialias": true,
    "FontWidthSpacing": 1.0,
    "LineSpacing": 1.1,
    "columnCount": 120,
    "rowCount": 36,
    "CursorType": 2,       // 0 = Block, 1 = Underline, 2 = Vertical Bar
    "CursorBlink": true,

    // --- Developer Ergonomics & Agent Alerts ---
    "useOptionAsMetaKey": true,
    "Bell": false,         // Disable loud audible beep
    "VisualBell": false,
    "BellBadge": true,     // Show badge when background agent/command rings bell
    "ShowActiveProcessInTitle": true,
    "ShowRepresentedURLInTitle": true,
    "ShowWindowSettingsNameInTitle": false,
    "ShowDimensionsInTitle": false,
    "shellExitAction": 1,  // Close cleanly if shell exits with status 0
    "TerminalType": "xterm-256color",
    "UseBrightBold": false,
]

let outPath = CommandLine.arguments.count > 1
    ? CommandLine.arguments[1]
    : "Catppuccin-Mocha.terminal"

let plistData = try! PropertyListSerialization.data(
    fromPropertyList: profile,
    format: .xml,
    options: 0
)
try! plistData.write(to: URL(fileURLWithPath: outPath))
print("Wrote valid Apple Terminal profile -> \(outPath)")
