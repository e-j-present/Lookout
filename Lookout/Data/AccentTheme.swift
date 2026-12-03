//
//  AccentTheme.swift
//  Lookout
//

import Foundation
import Observation
import SwiftUI
import UIKit

@Observable
final class AccentTheme {
    static let shared = AccentTheme()

    private static let storageKey = "lookoutAccentColor"
    private static let defaultHex = "#000000"

    private(set) var accentHex: String {
        didSet {
            UserDefaults.standard.set(accentHex, forKey: Self.storageKey)
        }
    }

    var accentColor: Color {
        Color(hex: accentHex)
    }

    private init() {
        accentHex = UserDefaults.standard.string(forKey: Self.storageKey)
            ?? Self.defaultHex
    }

    func setAccentColor(_ color: Color) {
        guard let hex = color.hexRGB else { return }
        accentHex = hex
    }

    func setAccentHex(_ hex: String) {
        accentHex = hex
    }

    func resetToDefault() {
        accentHex = Self.defaultHex
    }
}

extension Color {
    /// The user's chosen accent color (see the Profile page). Use this instead of `.primary` or `.black`
    /// for buttons, toggles, selected circles and other interactive elements. Titles stay `.primary`.
    static var lookoutAccent: Color { AccentTheme.shared.accentColor }

    init(hex: String) {
        let cleanedHex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        let value = UInt64(cleanedHex, radix: 16) ?? 0

        let red = Double((value >> 16) & 0xFF) / 255
        let green = Double((value >> 8) & 0xFF) / 255
        let blue = Double(value & 0xFF) / 255

        self.init(red: red, green: green, blue: blue)
    }

    fileprivate var hexRGB: String? {
        let color = UIColor(self)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0

        guard color.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else {
            return nil
        }

        return String(
            format: "#%02X%02X%02X",
            Int(round(red * 255)),
            Int(round(green * 255)),
            Int(round(blue * 255))
        )
    }
}
