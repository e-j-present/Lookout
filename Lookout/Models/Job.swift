//
//  Job.swift
//  Lookout
//

import Foundation

// MARK: - Job
// store job related info
struct Job: Identifiable{
    var role: String
    var company: String
    var source: JobSource
    var status: JobStatus
    var isFavorite: Bool = false
    /// Every reminder for this job. See `ViewModel.reminders` for all reminders across jobs.
    var reminders: [Reminder] = []
    let id = UUID()
    
    var notes: [NoteItem] = []
    var materials: [Material] = []

    /// Which interview round the user is currently on (1-based). Only meaningful when `status == .interviewing`.
    var interviewRound: Int = 1
    /// The stage the job was in when it was closed, so the timeline can still show how far it got.
    var stageBeforeClosed: JobStatus? = nil
    /// How many interview rounds this job has. No upper limit; grows as the user adds rounds.
    var totalInterviewRounds: Int = 1
    
    /// Link to the job posting.
    var link: String = ""
    
    /// job description
    var description: String = ""

    /// Optional application deadline.
    var deadline: Date? = nil

    /// Optional date for each stage. Saved/applied/offer/closed hold when the stage happened;
    /// online assessment and interviews hold when they will occur (date and time).
    var stageDates: [StageKey: Date] = [:]

    /// When the application was added to the app. Used as the saved date and as the fallback for skipped stages.
    let createdAt = Date()
    
    /// true once the job has moved past "Saved" (a job closed straight from Saved never counts as applied)
    var hasReachedApplied: Bool {
        status != .saved && !(status == .closed && stageBeforeClosed == .saved)
    }
    
    /// When the application was sent. If the job is already past "Saved" but has no date yet
    /// (for example it was added after applying), it falls back to when the job was created.
    /// nil while the job is still only saved.
    var appliedDate: Date? {
        get {
            return stageDates[.applied] ?? (hasReachedApplied ? createdAt : nil)
        }
        
        set{
            stageDates[.applied] = newValue
        }
    }
}
