//
//  CTextFieldInputType.swift
//  Lookout
//

import SwiftUI

/// Type of content the text field contains.
/// Sets the digital keyboard and provide auto-fill suggests based on this type
enum CTextFieldInputType{
    case email
    case password
    case url
    case fullName
    case firstName
    case lastName
    case genericText
    
    var keyboardType: UIKeyboardType {
        switch self{
        case .email:
            return .emailAddress
        case .url:
            return .URL
        default:
            return .default
        }
    }
    var textContentType: UITextContentType? {
        switch self{
        case .email:
            return .emailAddress
        case .password:
            return .password
        case .url:
            return .URL
        case .fullName:
            return .name
        case .firstName:
            return .givenName
        case .lastName:
            return .familyName
        default:
            return nil
        }
    }
}
