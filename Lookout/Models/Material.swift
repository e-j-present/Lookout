//
//  Material.swift
//  Lookout
//

import Foundation

// MARK: - Uploadable Material Struct
enum MaterialType: String{
    case resume = "Resume"
    case coverLetter = "Cover letter"
}

struct Material: Identifiable{
    var title: String
    var type: MaterialType
    var date: Date
    var id = UUID()
    
    var uploadedDate: String{
        return date.formatted(
            .dateTime
            .month(.abbreviated)
            .day(.twoDigits)
        )
    }
}
