//
//  JobStatus.swift
//  Lookout
//

import Foundation

enum JobStatus: String, CaseIterable, Hashable{
    case saved
    case applied
    case onlineAssessment
    case interviewing
    case offer
    /// Rejected, withdrew, or not interested. Hidden from the main list unless the Closed filter is on.
    case closed

    /// Statuses a user can pick when creating an application (everything except `.closed`).
    static var selectableCases: [JobStatus] {
        allCases.filter { $0 != .closed }
    }

    var label: String{
        switch self{
        case .closed:
            return "Closed"
        case .saved:
            return "Saved"
        case .applied:
            return "Applied"
        case .onlineAssessment:
            return "Online Assessment"
        case .interviewing:
            return "Interviewing "
        case .offer:
            return "Offer"
        @unknown default:
            return "Unknown Status"
        }
    }
}
