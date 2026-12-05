//
//  StageKey.swift
//  Lookout
//

import Foundation

/// Identifies one stage of a job. Interviews are keyed by round (1-based).
enum StageKey: Hashable {
    case saved
    case applied
    case onlineAssessment
    case interview(Int)
    case offer
    case closed

    /// true for stages that are scheduled ahead of time (and so include a time and may be in the future)
    var isScheduled: Bool {
        switch self {
        case .onlineAssessment, .interview: return true
        default: return false
        }
    }
}
