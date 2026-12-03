//
//  ViewModel.swift
//  Lookout
//
import Foundation
import Observation

// MARK: - User Enum
struct User{
    let name: String
    let email: String
    let password: String
}

// MARK: - Note Type
enum NoteType: String, CaseIterable, Hashable{
    case recruiter
    case referral
    case interviewRound
    case general
    
    var label: String{
        switch self{
        case .recruiter:
            return "Recruiter"
        case .referral:
            return "Referral"
        case .interviewRound:
            return "Interview Round"
        case .general:
            return "General"
        @unknown default:
            return "Unknown Note Type"
        }
    }
}

// MARK: - Job Related Enums
enum JobStatus: String, CaseIterable, Hashable{
    case saved
    case applied
    case onlineAssesment
    case interviewing
    case offer
    /// Rejected, withdrew, or not interested. Hidden from the main list unless the Closed filter is on.
    case closed

    /// Statuses a user can pick when creating an application (everything except `.closed`).
    static var selectableCases: [JobStatus] {
        allCases.filter { $0 != .closed }
    }

    var label: String{
        switch self{
        case .closed:
            return "Closed"
        case .saved:
            return "Saved"
        case .applied:
            return "Applied"
        case .onlineAssesment:
            return "Online Assesment"
        case .interviewing:
            return "Interviewing "
        case .offer:
            return "Offer"
        @unknown default:
            return "Unknown Status"
        }
    }
}

enum JobSource: CaseIterable, Hashable{
    static var allCases: [JobSource] {
        return [.linkedin, .indeed, .handshake, .other(nil)]
    }
    
    case linkedin
    case indeed
    case handshake
    case other(String?)
    
    var label: String{
        switch self{
        case .linkedin:
            return "LinkedIn"
        case .indeed:
            return "Indeed"
        case .handshake:
            return "Handshake"
        case .other(let source):
            return source?.capitalized ?? "Other"
        }
    }
    
    /// Equality used for filtering. Every `.other(...)` counts as the same source,
    /// so the "Other" filter chip matches any custom source regardless of its text.
    func isSameSource(as source: JobSource) -> Bool {
        switch (self, source) {
        case (.other, .other):
            return true
        default:
            return self == source
        }
    }

    static func stringToJobSource(_ string: String) -> JobSource {
        switch string.lowercased() {
        case "linkedin":
            return .linkedin
        case "indeed":
            return .indeed
        case "handshake":
            return .handshake
        default:
            return .other(string)
        }
    }
}

enum JobFilter: Hashable{
    case status(JobStatus)
    case source(JobSource)
    
    var type: String {
        switch self{
        case .status:
            return "status"
        case .source:
            return "source"
        }
    }
    
    var label: String {
        switch self{
        case .status(let s):
            return s.label
        case .source(let s):
            return s.label
        }
    }
}


// store job related info
struct Job: Identifiable{
    var role: String
    var company: String
    var source: JobSource
    var status: JobStatus
    var isFavorite: Bool = false
    /// Every reminder for this job. See `ViewModel.reminders` for all reminders across jobs.
    var reminders: [Reminder] = []
    let id = UUID()
    
    var notes: [NoteItem] = []
    var materials: [Material] = []

    /// Which interview round the user is currently on (1-based). Only meaningful when `status == .interviewing`.
    var interviewRound: Int = 1
    /// The stage the job was in when it was closed, so the timeline can still show how far it got.
    var stageBeforeClosed: JobStatus? = nil
    /// How many interview rounds this job has. No upper limit; grows as the user adds rounds.
    var totalInterviewRounds: Int = 1
    
    /// Link to the job posting.
    var link: String = ""
    
    /// job description
    var description: String = ""

    /// Optional application deadline.
    var deadline: Date? = nil

    /// Optional date for each stage. Saved/applied/offer/closed hold when the stage happened;
    /// online assessment and interviews hold when they will occur (date and time).
    var stageDates: [StageKey: Date] = [:]

    /// When the application was added to the app. Used as the saved date and as the fallback for skipped stages.
    let createdAt = Date()
    
    /// true once the job has moved past "Saved" (a job closed straight from Saved never counts as applied)
    var hasReachedApplied: Bool {
        status != .saved && !(status == .closed && stageBeforeClosed == .saved)
    }
    
    /// When the application was sent. If the job is already past "Saved" but has no date yet
    /// (for example it was added after applying), it falls back to when the job was created.
    /// nil while the job is still only saved.
    var appliedDate: Date? {
        get {
            return stageDates[.applied] ?? (hasReachedApplied ? createdAt : nil)
        }
        
        set{
            stageDates[.applied] = newValue
        }
    }
}

/// Identifies one stage of a job. Interviews are keyed by round (1-based).
enum StageKey: Hashable {
    case saved
    case applied
    case onlineAssessment
    case interview(Int)
    case offer
    case closed

    /// true for stages that are scheduled ahead of time (and so include a time and may be in the future)
    var isScheduled: Bool {
        switch self {
        case .onlineAssessment, .interview: return true
        default: return false
        }
    }
}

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

// MARK: - Uploadable Material Struct
enum MaterialType: String{
    case resume = "Resume"
    case coverLetter = "Cover letter"
}

struct Material: Identifiable{
    var title: String
    var type: MaterialType
    var date: Date
    var id = UUID()
    
    var uploadedDate: String{
        return date.formatted(
            .dateTime
            .month(.abbreviated)
            .day(.twoDigits)
        )
    }
}

// MARK: - Create Account Enum Errors
/// One of the fields below is missing information
enum EmptyAccountInfo{
    case name
    case email
    case password
    /// resets the UI when there are no issues
    case reset
}
/// Password specific issues. Right now it only checks if the password is weak.
/// In the future this is where it will check if contains the right amount of characters, special characters, etc.
enum PasswordInfo{
    case weak
    /// resets the UI when there are no  issues
    case reset
}
/// When creating an accout, an AccountError can generate.
/// Each Account Error will have a sub type with additional information
enum AccountErrors{
    case emptyAccountInfo(EmptyAccountInfo)
    case passwordInfo(PasswordInfo)
}

// MARK: - View Model
@Observable
final class ViewModel {
    // singleton class
    static let shared = ViewModel()

    // prevents external inits (ensures you always use shared)
    private init() {}

    // list of users with an account
    var users: [User] = [User(name: "John", email: "john@utexas.edu", password: "12345678")]
    
    // current signed in user. Nil means no user is signed in
    var loggedInUser: User? = nil
    
    // list of jobs
    var jobs: [Job] = [] // [Job(role: "Test Role", company: "Test Company", source: .other("Test Source"), status: .applied)]
    // list of favorite jobs
    var favoriteJobs: [Job] = [] // TODO: Remove this array and replace with showFavorites Bool
    // true to show only favorites, false otherwise
    var showFavorites: Bool = false
    // list of all the filters
    var filters: Set<JobFilter> = []
    // set used to add filters to but does not save them in the main filters set until the user selects show
    var tempFilters: Set<JobFilter> = []
    // count of jobs shown; number of filtered items or the size of jobs if there are no filters
    var jobCount: Int = 0
    // text typed into the dashboard search bar; matched against role, company and source
    var searchText: String = ""
    
    // MARK: - Reminders
    // Reminders are stored on their job (`Job.reminders`). These are the ways to read them across all jobs.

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
    private func syncStageReminders(at i: Int) {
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

    var uploadedMaterials: [Material] = [
        Material(title: "My_Resume.pdf", type: .resume, date: Calendar.current.date(byAdding: .day, value: -5, to: Date())!),
        Material(title: "Google_CoverLetter.pdf", type: .coverLetter, date: Calendar.current.date(byAdding: .day, value: -3, to: Date())!),
    ]

    var filteredJobs: [Job] {
        return jobs.filter { getItemFromFilter(job: $0) && matchesSearch(job: $0) }
    }
    var isFiltered: Bool { !filters.isEmpty || !searchText.isEmpty || showFavorites }
    var hasFilters: Bool { !filters.isEmpty }

    // true if the job matches the current search text (case insensitive).
    // An empty search matches everything.
    func matchesSearch(job: Job) -> Bool {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if query.isEmpty { return true }

        return job.role.localizedCaseInsensitiveContains(query)
            || job.company.localizedCaseInsensitiveContains(query)
            || job.source.label.localizedCaseInsensitiveContains(query)
    }

    // stack of pushed screens, on top of the root view in RootView. See ViewModel+Navigation.swift
    var path: [Screen] = []

    func saveFilters(){
        filters = tempFilters
        tempFilters.removeAll()
    }
    
    func clearTempFilters(){
        tempFilters.removeAll()
    }
    
    func clearFilters(){
        filters.removeAll()
        tempFilters.removeAll()
        showFavorites = false
    }
    
    // true if any selected source filter matches this job's source.
    // Uses isSameSource so "Other" matches every custom source.
    func matchesSourceFilter(job: Job) -> Bool {
        return filters.contains { filter in
            if case .source(let source) = filter {
                return source.isSameSource(as: job.source)
            }
            return false
        }
    }

    // function used to get which items are viewed in the dashboard based on filters
    // true means the job is in the filtered set and should be displayed,
    // false means the job should not be displayed
    func getItemFromFilter(job: Job) -> Bool{
        // closed jobs only show up when the Closed filter is selected
        if job.status == .closed && !filters.contains(.status(.closed)) {
            return false
        }

        if showFavorites{
            if filters.isEmpty && job.isFavorite{
                return true
            }
           
        } else if filters.isEmpty{
            return true
        }
        
        
        if filters.contains(where: { $0.type == "status"}) && filters.contains(where: {$0.type == "source"}){
            if filters.contains(.status(job.status)) && matchesSourceFilter(job: job){
                if showFavorites{
                    if job.isFavorite{
                        return true
                    }
                } else{
                    return true
                }
            }
        } else if filters.contains(where: { $0.type == "status"}){
            if filters.contains(.status(job.status)){
                if showFavorites{
                    if job.isFavorite{
                        return true
                    }
                } else  {
                    return true
                }
            }
        } else if filters.contains(where: {$0.type == "source"}){
            if matchesSourceFilter(job: job){
                if showFavorites {
                    if job.isFavorite{
                        return true
                    }
                } else {
                    return true
                }
                
            }
        }
        
        
        return false
    }
    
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
        case .onlineAssesment: return 2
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
            jobs[i].status = .onlineAssesment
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
            if job.status == .onlineAssesment {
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
    // create an account, first checks user information (ie email not empty, password is good) and displays a UI element if there is an error
    func createAccount(firstName: String, email: String, password: String, passwordStrength: PasswordStrength, UIElement: (AccountErrors) -> Void){
        var isError = false
        if firstName.isEmpty{
            isError = true
            UIElement(.emptyAccountInfo(.name))
        }
        else if email.isEmpty{
            isError = true
            UIElement(.emptyAccountInfo(.email))
        }
        else if password.isEmpty{
            isError = true
            UIElement(.emptyAccountInfo(.password))
        }
        else {
            UIElement(.emptyAccountInfo(.reset))
        }
        
        if passwordStrength == .weak && !password.isEmpty{
            isError = true
            UIElement(.passwordInfo(.weak))
        }
        else{
            UIElement(.passwordInfo(.reset))
        }
        
        guard !isError else {return}
        let user = User(name: firstName, email: email, password: password)
        users.append(user)
        loggedInUser = user
        
    }
    // login method, returns true on success, false otherwise
    func login(email: String, password: String) -> Bool{
        for user in users{
            if user.email == email && user.password == password{
                loggedInUser = user
                return true
            }
        }
        return false
    }
}
