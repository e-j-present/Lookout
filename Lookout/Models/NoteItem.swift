//
//  NoteItem.swift
//  Lookout
//

import Foundation

struct NoteItem: Identifiable {
    var id: UUID = UUID()
    let tag: String
    let date: String
    let notes: String
}
