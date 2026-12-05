//
//  PasswordStrength.swift
//  Lookout
//

import SwiftUI

enum PasswordStrength: Int {
    case weak = 1
    case medium = 2
    case strong = 3
    case excellent = 4

    var label: String {
        switch self {
        case .weak: return "Weak"
        case .medium: return "Medium"
        case .strong: return "Strong"
        case .excellent: return "Excellent"
        }
    }
    
    var color: Color {
        switch self{
        case .weak:
            return .red
        case .medium:
            return .yellow
        case .strong:
            return .green.opacity(0.5)
        case .excellent:
            return .green
        }
    }
}
