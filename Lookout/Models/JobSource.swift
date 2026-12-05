//
//  JobSource.swift
//  Lookout
//

import Foundation

enum JobSource: CaseIterable, Hashable{
    static var allCases: [JobSource] {
        return [.linkedin, .indeed, .handshake, .other(nil)]
    }
    
    case linkedin
    case indeed
    case handshake
    case other(String?)
    
    var label: String{
        switch self{
        case .linkedin:
            return "LinkedIn"
        case .indeed:
            return "Indeed"
        case .handshake:
            return "Handshake"
        case .other(let source):
            return source?.capitalized ?? "Other"
        }
    }
    
    /// Equality used for filtering. Every `.other(...)` counts as the same source,
    /// so the "Other" filter chip matches any custom source regardless of its text.
    func isSameSource(as source: JobSource) -> Bool {
        switch (self, source) {
        case (.other, .other):
            return true
        default:
            return self == source
        }
    }

    static func stringToJobSource(_ string: String) -> JobSource {
        switch string.lowercased() {
        case "linkedin":
            return .linkedin
        case "indeed":
            return .indeed
        case "handshake":
            return .handshake
        default:
            return .other(string)
        }
    }
}
