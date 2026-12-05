//
//  TimelineStep.swift
//  Lookout
//

import Foundation

struct TimelineStep {
    let title: String
    var alias: String? = nil

    var displayTitle: String {
        alias ?? title
    }
}

// MARK: - Timeline Step Status
enum TimelineStepStatus {
    case completed
    case current
    case upcoming
}
