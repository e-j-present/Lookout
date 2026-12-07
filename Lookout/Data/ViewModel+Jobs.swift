//
//  ViewModel+Jobs.swift
//  Lookout
//
import Foundation

extension ViewModel {
    // method to create a job
    // Pass remindBeforeDeadline: true to also create the deadline reminder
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

    // Deletes a job, along with its notes, reminders and materials (they are stored on the job).
    // Any detail or edit screen for it is removed from the navigation stack so none is left pointing at a missing job.
    func deleteJob(id: UUID) {
        jobs.removeAll { $0.id == id }
        favoriteJobs.removeAll { $0.id == id }
        removeScreens(forJob: id)
    }

    // Number of jobs currently at the given stage. Used for the dashboard counts, which always reflect the current jobs.
    func count(with status: JobStatus) -> Int {
        jobs.filter { $0.status == status }.count
    }
}
