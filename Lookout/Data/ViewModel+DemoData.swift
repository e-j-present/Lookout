//
//  ViewModel+DemoData.swift
//  Lookout
//

import Foundation

// Throwaway helpers used for demonstrations.
extension ViewModel {
    // dummy method used for demostration that populates the jobs list with random data just to fill it
    func populateJobList() {
        let roles = ["iOS Developer", "Software Engineer", "Frontend Engineer",
                     "Backend Developer", "Mobile Engineer", "Data Scientist",
                     "Product Manager"]

        let companies = ["Apple", "Google", "Meta", "Netflix", "Amazon",
                         "Spotify", "Stripe", "Airbnb", "Uber", "Lyft", "Microsoft"]

        let sources: [JobSource] = [.handshake, .indeed, .linkedin, .other("ZipRecruiter")]
        let statuses = JobStatus.selectableCases

        var dummyJobs: [Job] = []

        // Generate 20 random jobs
        for _ in 1...20 {
            var job = Job(
                role: roles.randomElement()!,
                company: companies.randomElement()!,
                source: sources.randomElement()!,
                status: statuses.randomElement()!
            )
            // give scheduled stages a future date so the "Next:" banner has something to show
            let futureDate = Calendar.current.date(byAdding: .day, value: Int.random(in: 1...14), to: Date())
            if job.status == .onlineAssessment {
                job.stageDates[.onlineAssessment] = futureDate
            } else if job.status == .interviewing {
                job.stageDates[.interview(1)] = futureDate
            }
            dummyJobs.append(job)
        }

        // Generate 5 reminders attached to random jobs
        let calendar = Calendar.current
        let reminderTitles = [
            "Follow up on application",
            "Prepare for interview",
            "Complete assessment",
            "Send thank-you email",
            "Check application status"
        ]

        for title in reminderTitles {
            let index = dummyJobs.indices.randomElement()!

            let randomDays = Int.random(in: -15...14)
            let day = calendar.date(byAdding: .day, value: randomDays, to: Date())!
            let date = calendar.date(
                bySettingHour: Int.random(in: 9...17),
                minute: [0, 15, 30, 45].randomElement()!,
                second: 0,
                of: day) ?? day

            dummyJobs[index].reminders.append(Reminder(
                jobID: dummyJobs[index].id,
                title: title,
                company: dummyJobs[index].company,
                date: date))
        }

        jobs = dummyJobs
    }
    // dummy method used for demostration that removes all jobs from the list
    func clearJobList(){
        jobs = []
        filters.removeAll()
    }
}
