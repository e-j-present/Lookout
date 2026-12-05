//
//  AccountErrors.swift
//  Lookout
//

import Foundation

// MARK: - Create Account Enum Errors
/// One of the fields below is missing information
enum EmptyAccountInfo{
    case name
    case email
    case password
    /// resets the UI when there are no issues
    case reset
}
/// Password specific issues. Right now it only checks if the password is weak.
/// In the future this is where it will check if contains the right amount of characters, special characters, etc.
enum PasswordInfo{
    case weak
    /// resets the UI when there are no  issues
    case reset
}
/// When creating an accout, an AccountError can generate.
/// Each Account Error will have a sub type with additional information
enum AccountErrors{
    case emptyAccountInfo(EmptyAccountInfo)
    case passwordInfo(PasswordInfo)
}
