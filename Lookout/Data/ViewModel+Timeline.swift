//
//  ViewModel+Timeline.swift
//  Lookout
//

import Foundation

extension ViewModel {
    // MARK: - Stage Timeline
    // The timeline is: Saved, Applied, Online Assessment, Interview (1...N), Offer.
    // JobStatus stays the source of truth; the interview rounds are tracked on the Job.

    /// Number of interview steps shown for the job (always at least 1, and never fewer than the current round).
    func interviewStepCount(for job: Job) -> Int {
        max(job.totalInterviewRounds, job.interviewRound, 1)
    }

    /// Steps displayed in the stage timeline. With one interview there is no number ("Interview"),
    /// with two or more each round is numbered ("Interview 1", "Int. 1", ...).
    func timelineSteps(for job: Job) -> [TimelineStep] {
        var steps = timelineSteps(rounds: interviewStepCount(for: job))

        // a closed job gets a "Closed" step right after the stage it reached before closing
        if job.status == .closed {
            steps.insert(TimelineStep(title: "Closed"), at: currentStepIndex(for: job))
        }
        return steps
    }

    /// Same as `timelineSteps(for:)` but for an explicit number of interview rounds (used by the update stage draft).
    func timelineSteps(rounds: Int) -> [TimelineStep] {
        let rounds = max(rounds, 1)

        var steps: [TimelineStep] = [
            TimelineStep(title: "Saved"),
            TimelineStep(title: "Applied"),
            TimelineStep(title: "Online Assessment", alias: "OA")
        ]

        if rounds == 1 {
            steps.append(TimelineStep(title: "Interview", alias: "Int."))
        } else {
            for round in 1...rounds {
                steps.append(TimelineStep(title: "Interview \(round)", alias: "Int. \(round)"))
            }
        }

        steps.append(TimelineStep(title: "Offer"))
        return steps
    }

    /// The soonest scheduled event (online assessment or interview) that hasn't passed yet, or nil if there isn't one.
    /// Closed jobs have no next event.
    func nextEvent(for job: Job) -> (title: String, date: Date)? {
        guard job.status != .closed else { return nil }
        let rounds = interviewStepCount(for: job)
        let now = Date()

        // only events at or after the job's current stage count (earlier ones are behind the job)
        let current = currentStepIndex(for: job)
        func stepIndex(of key: StageKey) -> Int {
            switch key {
            case .onlineAssessment: return 2
            case .interview(let round): return 2 + round
            default: return -1
            }
        }
        
        let upcoming = job.stageDates
            .filter { key, date in
                key.isScheduled
                && date >= now
                && stepIndex(of: key) >= current
                && stepIndex(of: key) <= 2 + rounds
            }
            .min { $0.value < $1.value }

        guard let (key, date) = upcoming else { return nil }

        switch key {
        case .onlineAssessment:
            return ("Online assessment", date)
        case .interview(let round):
            return (rounds == 1 ? "Interview" : "Interview \(round)", date)
        default:
            return nil
        }
    }

    /// Index into `timelineSteps(for:)` of the job's current stage.
    func currentStepIndex(for job: Job) -> Int {
        let rounds = interviewStepCount(for: job)
        switch job.status {
        case .saved: return 0
        case .applied: return 1
        case .onlineAssessment: return 2
        case .interviewing: return 2 + min(max(job.interviewRound, 1), rounds)
        case .offer: return 3 + rounds
        case .closed:
            // the "Closed" step sits right after the stage the job reached before closing
            var previous = job
            previous.status = (job.stageBeforeClosed == .closed ? nil : job.stageBeforeClosed) ?? .applied
            return currentStepIndex(for: previous) + 1
        }
    }

    /// Moves the job to the timeline step at `stepIndex` (an index into `timelineSteps`).
    /// An index one past the last step (Offer) closes the job.
    /// Pass `rounds` to also set how many interview rounds the job has (defaults to the job's current count).
    /// Pass `dates` to replace the job's stage dates (dates for interview rounds that no longer exist are dropped).
    func setStage(jobID: UUID, stepIndex: Int, rounds: Int? = nil, dates: [StageKey: Date]? = nil) {
        guard let i = jobs.firstIndex(where: { $0.id == jobID }) else { return }
        let rounds = max(rounds ?? interviewStepCount(for: jobs[i]), 1)

        if let dates {
            jobs[i].stageDates = dates.filter { key, _ in
                if case .interview(let round) = key { return round <= rounds }
                return true
            }
        }

        // remember where the job was before closing it
        if stepIndex > 3 + rounds, jobs[i].status != .closed {
            jobs[i].stageBeforeClosed = jobs[i].status
        }

        jobs[i].totalInterviewRounds = rounds
        jobs[i].interviewRound = min(max(jobs[i].interviewRound, 1), rounds)

        switch stepIndex {
        case ...0:
            jobs[i].status = .saved
        case 1:
            jobs[i].status = .applied
        case 2:
            jobs[i].status = .onlineAssessment
        case 3...(2 + rounds):
            jobs[i].status = .interviewing
            jobs[i].interviewRound = stepIndex - 2
        case 3 + rounds:
            jobs[i].status = .offer
        default:
            jobs[i].status = .closed
        }

        // stage reminders follow the stage dates (and go away with removed dates or rounds)
        syncStageReminders(at: i)
    }

    /// Adds another interview round and moves the job to it.
    func addInterviewRound(jobID: UUID) {
        guard let i = jobs.firstIndex(where: { $0.id == jobID }) else { return }
        let newTotal = interviewStepCount(for: jobs[i]) + 1
        jobs[i].totalInterviewRounds = newTotal
        jobs[i].interviewRound = newTotal
        jobs[i].status = .interviewing
    }
}
