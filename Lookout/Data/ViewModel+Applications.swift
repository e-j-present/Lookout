//
//  ViewModel+Applications.swift
//  Lookout
//

import Foundation

// Editing an existing application.
extension ViewModel {
    /// Writes the edit application screen's draft to the job. Returns false if the job no longer exists.
    /// - the source is resolved from the dropdown choice (or the typed "Other" name)
    /// - an applied date earlier than the saved date moves the saved date back
    /// - the deadline goes through `updateDeadline`, which also moves (or removes) the deadline reminder
    @discardableResult
    func updateApplication(jobID: UUID, draft: ApplicationDraft) -> Bool {
        guard let index = jobs.firstIndex(where: { $0.id == jobID }) else { return false }

        jobs[index].company = draft.company
        jobs[index].role = draft.role
        jobs[index].link = draft.link
        jobs[index].description = draft.description
        updateDeadline(jobID: jobID, deadline: draft.deadline)

        if let source = resolveSource(selection: draft.sourceSelection, otherName: draft.otherSourceName) {
            jobs[index].source = source
        }

        if let appliedDate = draft.appliedDate {
            jobs[index].appliedDate = appliedDate
            let saved = jobs[index].stageDates[.saved] ?? jobs[index].createdAt
            if appliedDate < saved {
                jobs[index].stageDates[.saved] = appliedDate
            }
        }
        return true
    }

    /// The source for a dropdown choice, or nil if nothing matches (the job's source is left as is).
    /// "Other" with no name typed gives `.other(nil)`.
    private func resolveSource(selection: String?, otherName: String) -> JobSource? {
        guard let selection else { return nil }

        if selection == JobSource.other(nil).label {
            let name = otherName.trimmingCharacters(in: .whitespaces)
            return name.isEmpty ? .other(nil) : JobSource.stringToJobSource(name)
        }
        return JobSource.allCases.first(where: { $0.label == selection })
    }
}
