//
//  StageDraft.swift
//  Lookout
//

import Foundation

/// The values on the update stage screen. Nothing is written to the job until Save,
/// so closing the screen discards the draft.
///
/// Row layout: 0 Saved, 1 Applied, 2 OA, 3...(2+rounds) Interview(s), (3+rounds) Offer, (4+rounds) Closed
struct StageDraft {
    /// index of the selected row
    var selectedStep: Int
    /// number of interview rounds in the draft
    var roundCount: Int
    /// draft dates for each stage
    var dates: [StageKey: Date]
    /// when the job was created. Used as the date for stages that were reached but have none.
    let createdAt: Date

    /// Stages the job already reached but has no date for fall back to when the application was created.
    init(createdAt: Date, stageDates: [StageKey: Date], rounds: Int, selectedStep: Int) {
        self.createdAt = createdAt
        self.roundCount = rounds
        self.selectedStep = selectedStep
        self.dates = Self.reconcile(
            stageDates,
            selected: selectedStep,
            rounds: rounds,
            defaultDate: createdAt,
            createdAt: createdAt)
    }

    // MARK: - Row layout
    var offerIndex: Int { 3 + roundCount }
    var closedIndex: Int { 4 + roundCount }
    var lastInterviewIndex: Int { 2 + roundCount }

    func isCompleted(_ index: Int) -> Bool {
        // a closed application never reached the offer stage
        if selectedStep == closedIndex && index == offerIndex { return false }
        return index < selectedStep
    }

    /// The stage key for a row, or nil for rows without one.
    func stageKey(for index: Int) -> StageKey? {
        switch index {
        case 0: return .saved
        case 1: return .applied
        case 2: return .onlineAssessment
        case 3...lastInterviewIndex: return .interview(index - 2)
        case offerIndex: return .offer
        case closedIndex: return .closed
        default: return nil
        }
    }

    // MARK: - Reminder
    /// The stage the reminder toggle applies to: the selected stage, if it is scheduled (online assessment or an interview).
    var selectedScheduledKey: StageKey? {
        guard let key = stageKey(for: selectedStep), key.isScheduled else { return nil }
        return key
    }

    /// The selected stage when it can have a reminder: it is scheduled and has a date.
    var reminderKey: StageKey? {
        guard let key = selectedScheduledKey, dates[key] != nil else { return nil }
        return key
    }

    /// Caption under the reminder toggle when the selected stage can't have a reminder.
    var reminderCaption: String? {
        if reminderKey != nil { return nil }
        if selectedScheduledKey != nil { return "Add a date to this stage to set a reminder." }
        return "The current stage can't have a reminder. Choose an online assessment or interview."
    }

    // MARK: - Changes
    /// Selects a row and updates the draft dates to match:
    /// stages that were reached get a date if they have none, and "happened" dates for stages not reached are cleared.
    mutating func select(_ index: Int) {
        selectedStep = index
        dates = Self.reconcile(
            dates,
            selected: index,
            rounds: roundCount,
            defaultDate: Date(),
            createdAt: createdAt)
    }

    /// Sets a date. If it is earlier than the saved date, the saved date moves back with it.
    mutating func setDate(_ key: StageKey, _ date: Date) {
        dates[key] = date
        if key != .saved, let saved = dates[.saved], date < saved {
            dates[.saved] = date
        }
    }

    /// Adds another interview round and selects it.
    mutating func addRound() {
        roundCount += 1
        select(lastInterviewIndex)
    }

    /// Removes the last interview round (only allowed while there are 2+). Returns false if nothing was removed.
    @discardableResult
    mutating func removeLastRound() -> Bool {
        guard roundCount > 1 else { return false }
        let removedIndex = lastInterviewIndex
        dates[.interview(roundCount)] = nil
        roundCount -= 1

        var newSelection = selectedStep
        if selectedStep == removedIndex {
            newSelection = removedIndex - 1
        } else if selectedStep > removedIndex {
            newSelection -= 1
        }
        select(newSelection)
        return true
    }

    // MARK: - Dates
    /// Fills in and clears the "happened" dates (saved, applied, offer) and fills the online assessment date for the selected stage.
    /// - Saved always has a date (when the application was created).
    /// - The selected stage gets `defaultDate` if it has none, earlier skipped stages get `createdAt`.
    /// - Applied and offer dates for stages that haven't been reached are removed. Closed has no date.
    /// Scheduled dates (online assessment and interviews) are never changed here.
    static func reconcile(
        _ dates: [StageKey: Date],
        selected: Int,
        rounds: Int,
        defaultDate: Date,
        createdAt: Date
    ) -> [StageKey: Date] {
        var result = dates
        let offer = 3 + rounds
        let closed = 4 + rounds

        if result[.saved] == nil {
            result[.saved] = createdAt
        }
        if selected >= 1 && result[.applied] == nil {
            result[.applied] = selected == 1 ? defaultDate : createdAt
        }
        // online assessment works like saved/applied: reaching it, or skipping past it, gives it a date
        if selected >= 2 && selected < closed && result[.onlineAssessment] == nil {
            result[.onlineAssessment] = selected == 2 ? defaultDate : createdAt
        }
        if selected == offer && result[.offer] == nil {
            result[.offer] = defaultDate
        }

        if selected < 1 { result[.applied] = nil }
        if selected < offer { result[.offer] = nil }

        return result
    }
}
