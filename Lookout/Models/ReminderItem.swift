//
//  ReminderItem.swift
//  Lookout
//

import Foundation

struct ReminderItem: Identifiable {
    var id = UUID()
    let title: String
    let subtitle: String
}
