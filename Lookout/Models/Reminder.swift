//
//  Reminder.swift
//  Lookout
//

import Foundation

// MARK: - Reminder Struct

/// How long before a reminder's date and time the user wants to be notified.
/// (Notifications aren't wired yet; this is only stored on the reminder.)
enum ReminderNotifyOption: CaseIterable, Hashable {
    case atTime, hourBefore, dayBefore

    var label: String {
        switch self {
        case .atTime: return "At time"
        case .hourBefore: return "1 hour before"
        case .dayBefore: return "1 day before"
        }
    }
}

/// What a reminder belongs to. Deadline and stage reminders follow the job's deadline / stage dates when they change,
/// custom reminders (made in the reminder modal) never change on their own.
enum ReminderKind: Hashable {
    case custom
    /// created from the application deadline (the "Remind me 2 days before" toggle)
    case deadline
    /// created from a scheduled stage (online assessment or an interview round)
    case stage(StageKey)
}

struct Reminder: Identifiable{
    let id: UUID
    /// the job this reminder belongs to
    var jobID: UUID
    var title: String
    var company: String
    /// the date and time the reminder is due
    var date: Date
    var notify: ReminderNotifyOption
    var kind: ReminderKind

    init(
        jobID: UUID,
        title: String,
        company: String,
        date: Date,
        notify: ReminderNotifyOption = .dayBefore,
        kind: ReminderKind = .custom
    ) {
        self.id = UUID()
        self.jobID = jobID
        self.title = title
        self.company = company
        self.date = date
        self.notify = notify
        self.kind = kind
    }

    // pieces of the date, taken from the user's current calendar
    var year: Int { Calendar.current.component(.year, from: date) }
    var month: Int { Calendar.current.component(.month, from: date) }
    var day: Int { Calendar.current.component(.day, from: date) }
    var hour: Int { Calendar.current.component(.hour, from: date) }
    var min: Int { Calendar.current.component(.minute, from: date) }

    /// e.g. "Wed, Oct 15 • 6:00 PM • 1 day before". Used in the application's reminder list.
    var detailSubtitle: String {
        let day = date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
        let time = date.formatted(date: .omitted, time: .shortened)
        return "\(day) • \(time) • \(notify.label)"
    }

    func formatRelativeDate() -> String {
        let calendar = Calendar.current
        let now = Date()
        
        // Normalize dates to midnight to calculate accurate day differences
        let startOfNow = calendar.startOfDay(for: now)
        let startOfTarget = calendar.startOfDay(for: date)
        
        // Calculate the difference in days
        let dayComponents = calendar.dateComponents([.day], from: startOfNow, to: startOfTarget)
        guard let dayDifference = dayComponents.day else { return "" }
        
        // Determine the date prefix (Today, Tomorrow, X days/weeks ago, or Abbreviated Weekday)
        var datePrefix = ""
        
        if dayDifference == 0 {
            datePrefix = "Today"
        } else if dayDifference == 1 {
            datePrefix = "Tomorrow"
        } else if dayDifference < 0 {
            let absDays = abs(dayDifference)
            if absDays <= 7 {
                datePrefix = "\(absDays) \(absDays == 1 ? "day" : "days") ago"
            } else {
                let weeksAgo = absDays / 7
                datePrefix = "\(weeksAgo) \(weeksAgo == 1 ? "week" : "weeks") ago"
            }
        } else {
            // Future dates beyond tomorrow use the abbreviated weekday
            let weekdayFormatter = DateFormatter()
            weekdayFormatter.dateFormat = "E" // e.g., "Mon", "Tue"
            datePrefix = weekdayFormatter.string(from: date)
        }
        
        // Format the time component (12-hour format with am/pm)
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "h:mm a" // e.g., "3:30 PM"
        let timeString = timeFormatter.string(from: date).lowercased()
        
        return "\(datePrefix) \(timeString)"
    }
    
    func getMonthAsName() -> String{
        date.formatted(.dateTime.month(.abbreviated))
    }
    
    // used to turn the reminder into an alert in the dashboard
    // if the date is with x days of current date, return true, false otherwise
    func isWithinDays(days: Int) -> Bool {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let targetDate = calendar.startOfDay(for: date)

        guard let endDate = calendar.date(byAdding: .day, value: days, to: today) else {
            return false
        }

        return targetDate >= today && targetDate <= endDate
    }
    // used to turn the reminder into an alert in the dashboard
    // if the date for the reminder is past the current date, return true, false otherwise.
    func isPastDate() -> Bool {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let targetDate = calendar.startOfDay(for: date)

        return targetDate < today
    }
}
