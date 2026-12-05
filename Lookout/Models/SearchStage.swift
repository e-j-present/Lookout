//
//  SearchStage.swift
//  Lookout
//

import Foundation

enum SearchStage: String, CaseIterable, Identifiable {
    case justStarting = "Just starting"
    case alreadyApplying = "Already applying"
    case interviewing = "Interviewing"

    var id: String { rawValue }
}
