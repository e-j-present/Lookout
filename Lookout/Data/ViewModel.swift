//
//  ViewModel.swift
//  Lookout
//
import Foundation
import Observation

// App-wide state. Stored properties live here; the behavior is split by responsibility into the
// ViewModel+*.swift extensions (Account, Filtering, Jobs, Reminders, Timeline, Navigation, DemoData).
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

    // the date the user wants an offer by. Set in onboarding and changed in Profile. See ViewModel+OfferGoal.swift
    var offerGoalDate: Date = Calendar.current.date(byAdding: .weekOfYear, value: 12, to: Date()) ?? Date()

    // list of uploaded matieral the user can access throughout the app. Prestored with some values because the simulator does not come with additional pdfs
    var uploadedMaterials: [Material] = [
        Material(title: "My_Resume.pdf", type: .resume, date: Calendar.current.date(byAdding: .day, value: -5, to: Date())!),
        Material(title: "Google_CoverLetter.pdf", type: .coverLetter, date: Calendar.current.date(byAdding: .day, value: -3, to: Date())!),
    ]

    // stack of pushed screens, on top of the root view in RootView. See ViewModel+Navigation.swift
    var path: [Screen] = []
}
