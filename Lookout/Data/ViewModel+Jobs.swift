//
//  ViewModel+Jobs.swift
//  Lookout
//

import Foundation

extension ViewModel {
    // method to create a job
    /// Pass `remindBeforeDeadline: true` to also create the deadline reminder
    /// (`defaultDeadlineReminderDays` before the job's deadline). It is skipped if the job has no deadline.
    func createJob(job: Job, remindBeforeDeadline: Bool = false){
        var job = job
        if remindBeforeDeadline, let deadline = job.deadline {
            job.reminders.append(Reminder(
                jobID: job.id,
                title: "Application deadline",
                company: job.company,
                date: deadlineReminderDate(for: deadline),
                notify: .atTime,
                kind: .deadline))
        }
        jobs.append(job)
    }
}
