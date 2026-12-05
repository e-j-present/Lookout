//
//  ViewModel+Reminders.swift
//  Lookout
//

import Foundation

// Everything about reminders: the constants, reading them across jobs, and keeping them in step with deadlines and stages.
extension ViewModel {
    /// Default number of days before the application deadline for the "Remind me ... before" reminder.
    /// TODO: replace with the value from the settings page once it is wired.
    static let defaultDeadlineReminderDays = 2
    /// Hour of the day (24h) used for reminders that are created from a date with no time, like the deadline.
    static let defaultReminderHour = 9
    /// Max number of reminders shown in the dashboard's "Due Soon" quick look.
    static let dashboardReminderLimit = 10

    /// Every reminder from every job, ordered by due date (soonest first).
    var reminders: [Reminder] {
        jobs.flatMap(\.reminders).sorted { $0.date < $1.date }
    }

    /// Reminders for the dashboard quick look: due yesterday or later (anything overdue longer is hidden),
    /// ordered by due date and limited to `dashboardReminderLimit`. Upcoming reminders always show, however far away.
    var dashboardReminders: [Reminder] {
        let calendar = Calendar.current
        let startOfToday = calendar.startOfDay(for: Date())
        let startOfYesterday = calendar.date(byAdding: .day, value: -1, to: startOfToday) ?? startOfToday

        return Array(reminders.filter { $0.date >= startOfYesterday }.prefix(Self.dashboardReminderLimit))
    }

    /// The date a deadline reminder is due: `daysBefore` days before the deadline, at `defaultReminderHour`.
    func deadlineReminderDate(for deadline: Date, daysBefore: Int = ViewModel.defaultDeadlineReminderDays) -> Date {
        let calendar = Calendar.current
        let day = calendar.date(byAdding: .day, value: -daysBefore, to: calendar.startOfDay(for: deadline)) ?? deadline
        return calendar.date(bySettingHour: Self.defaultReminderHour, minute: 0, second: 0, of: day) ?? day
    }

    /// Title used for a scheduled stage's reminder, like "Online assessment" or "Interview 2".
    func stageReminderTitle(for key: StageKey, rounds: Int) -> String {
        switch key {
        case .onlineAssessment:
            return "Online assessment"
        case .interview(let round):
            return rounds == 1 ? "Interview" : "Interview \(round)"
        default:
            return "Stage"
        }
    }

    /// Adds a custom reminder to a job (used by the reminder modal).
    func addReminder(jobID: UUID, title: String, date: Date, notify: ReminderNotifyOption) {
        guard let i = jobs.firstIndex(where: { $0.id == jobID }) else { return }
        jobs[i].reminders.append(
            Reminder(jobID: jobID, title: title, company: jobs[i].company, date: date, notify: notify, kind: .custom))
    }

    /// Changes an existing reminder's title, date and notify option (used by the edit reminder screen).
    func updateReminder(jobID: UUID, reminderID: UUID, title: String, date: Date, notify: ReminderNotifyOption) {
        guard let i = jobs.firstIndex(where: { $0.id == jobID }),
              let r = jobs[i].reminders.firstIndex(where: { $0.id == reminderID }) else { return }
        jobs[i].reminders[r].title = title
        jobs[i].reminders[r].date = date
        jobs[i].reminders[r].notify = notify
    }

    /// Deletes a reminder from its job.
    func deleteReminder(jobID: UUID, reminderID: UUID) {
        guard let i = jobs.firstIndex(where: { $0.id == jobID }) else { return }
        jobs[i].reminders.removeAll { $0.id == reminderID }
    }

    /// Sets the job's deadline and keeps its deadline reminder in step:
    /// - clearing the deadline removes the deadline reminder
    /// - changing it moves an existing deadline reminder (keeping how many days before it was set)
    /// Other reminders are never touched. Setting a deadline on a job without a deadline reminder does not create one.
    func updateDeadline(jobID: UUID, deadline: Date?) {
        guard let i = jobs.firstIndex(where: { $0.id == jobID }) else { return }
        let calendar = Calendar.current
        let oldDeadline = jobs[i].deadline
        jobs[i].deadline = deadline

        guard let deadline else {
            jobs[i].reminders.removeAll { $0.kind == .deadline }
            return
        }

        for r in jobs[i].reminders.indices where jobs[i].reminders[r].kind == .deadline {
            var daysBefore = Self.defaultDeadlineReminderDays
            if let oldDeadline {
                let from = calendar.startOfDay(for: jobs[i].reminders[r].date)
                let to = calendar.startOfDay(for: oldDeadline)
                daysBefore = calendar.dateComponents([.day], from: from, to: to).day ?? daysBefore
            }
            jobs[i].reminders[r].date = deadlineReminderDate(for: deadline, daysBefore: daysBefore)
        }
    }

    /// Adds, or replaces, the reminder for a scheduled stage using that stage's date and time.
    func setStageReminder(jobID: UUID, key: StageKey) {
        guard let i = jobs.firstIndex(where: { $0.id == jobID }),
              key.isScheduled,
              let date = jobs[i].stageDates[key] else { return }

        jobs[i].reminders.removeAll { $0.kind == .stage(key) }
        jobs[i].reminders.append(Reminder(
            jobID: jobID,
            title: stageReminderTitle(for: key, rounds: interviewStepCount(for: jobs[i])),
            company: jobs[i].company,
            date: date,
            notify: .dayBefore,
            kind: .stage(key)))
    }

    /// Removes the reminder for a stage, if there is one.
    func removeStageReminder(jobID: UUID, key: StageKey) {
        guard let i = jobs.firstIndex(where: { $0.id == jobID }) else { return }
        jobs[i].reminders.removeAll { $0.kind == .stage(key) }
    }

    /// Whether the job has a reminder for the given stage.
    func hasStageReminder(jobID: UUID, key: StageKey) -> Bool {
        jobs.first(where: { $0.id == jobID })?.reminders.contains { $0.kind == .stage(key) } ?? false
    }

    /// Makes the job's stage reminders match its stage dates: a reminder follows its stage's date,
    /// and is removed when the stage no longer has a date or no longer exists.
    func syncStageReminders(at i: Int) {
        let rounds = interviewStepCount(for: jobs[i])
        var synced: [Reminder] = []

        for var reminder in jobs[i].reminders {
            guard case .stage(let key) = reminder.kind else {
                synced.append(reminder)
                continue
            }
            // dropped when the date was removed or the interview round no longer exists
            guard let date = jobs[i].stageDates[key] else { continue }
            if case .interview(let round) = key, round > rounds { continue }

            reminder.date = date
            reminder.title = stageReminderTitle(for: key, rounds: rounds)
            synced.append(reminder)
        }
        jobs[i].reminders = synced
    }
}
