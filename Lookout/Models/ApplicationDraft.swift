//
//  ApplicationDraft.swift
//  Lookout
//

import Foundation

/// The values on the edit application screen. The screen fills one of these in as the user types
/// and hands it to `ViewModel.updateApplication` on Save, so Cancel never touches the job.
struct ApplicationDraft {
    var company: String
    var role: String
    var link: String
    var description: String
    var deadline: Date?
    /// label picked in the source dropdown; `JobSource.other(nil).label` means a custom source named by `otherSourceName`
    var sourceSelection: String?
    var otherSourceName: String
    /// nil when the job hasn't been applied to yet, so there is no applied date to save
    var appliedDate: Date?
}
