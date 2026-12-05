//
//  NoteType.swift
//  Lookout
//

import Foundation

// MARK: - Note Type
enum NoteType: String, CaseIterable, Hashable{
    case recruiter
    case referral
    case interviewRound
    case general
    
    var label: String{
        switch self{
        case .recruiter:
            return "Recruiter"
        case .referral:
            return "Referral"
        case .interviewRound:
            return "Interview Round"
        case .general:
            return "General"
        @unknown default:
            return "Unknown Note Type"
        }
    }
}
