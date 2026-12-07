//
//  ViewModel+OfferGoal.swift
//  Lookout
//

import Foundation

// The date the user wants an offer by (set in onboarding, changed in settings) and the countdown shown on the dashboard.
extension ViewModel {
    /// Number of weeks left until the offer goal, counting a partial week as a full one.
    /// Zero when the goal is today, negative when it has passed.
    var weeksToOfferGoal: Int {
        let calendar = Calendar.current
        let days = calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: Date()),
            to: calendar.startOfDay(for: offerGoalDate)).day ?? 0
        return Int((Double(days) / 7).rounded(.up))
    }

    /// Text for the dashboard chip, like "11 weeks to offer goal".
    var offerGoalChipText: String {
        let weeks = weeksToOfferGoal
        if weeks < 0 { return "Offer goal date passed" }
        if weeks == 0 { return "Offer goal date reached" }
        return "\(weeks) \(weeks == 1 ? "week" : "weeks") to offer goal"
    }
}
