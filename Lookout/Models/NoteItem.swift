//
//  NoteItem.swift
//  Lookout
//
import Foundation

// A note added to a job application.
struct NoteItem: Identifiable {
    var id: UUID = UUID()
    let tag: String
    let date: String
    let notes: String
}
