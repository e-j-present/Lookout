//
//  JobFilter.swift
//  Lookout
//

import Foundation

enum JobFilter: Hashable{
    case status(JobStatus)
    case source(JobSource)
    
    var type: String {
        switch self{
        case .status:
            return "status"
        case .source:
            return "source"
        }
    }
    
    var label: String {
        switch self{
        case .status(let s):
            return s.label
        case .source(let s):
            return s.label
        }
    }
}
