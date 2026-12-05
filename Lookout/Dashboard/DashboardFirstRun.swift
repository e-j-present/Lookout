//
//  DashboardFirstRun.swift
//  Lookout
//
import SwiftUI

struct DashboardFirstRun: View {
    
    // when using filters, hide the following
    @State var showAnalyticSquare: Bool = true
    @State var showReminders: Bool = true
    @State var showApplicationHeading: Bool = true
    
    // Scroll position to bring the user back up when selecting filters
    private let DASHBOARD_ID = "DASHBOARD"
    @State private var scrollPosition = ScrollPosition(id: "DASHBOARD")
    
    @State var showAlert: Bool = true
    @State var showFilterSheet: Bool = false
    @Bindable var vm = ViewModel.shared
    var userName: String{
        if let user = vm.loggedInUser{
            return user.name
        }
        return "User"
    }
    var savedCount = ViewModel.shared.jobs.filter{$0.status == .saved}.count
    var appliedCount = ViewModel.shared.jobs.filter{$0.status == .applied}.count
    var onlineAssessmentCount = ViewModel.shared.jobs.filter{$0.status == .onlineAssessment}.count
    var interviewingCount = ViewModel.shared.jobs.filter{$0.status == .interviewing}.count
    var offerCount = ViewModel.shared.jobs.filter{$0.status == .offer}.count
    
    var body: some View {
        ScrollView(.vertical) {
            LazyVStack(spacing: 24, pinnedViews: [.sectionHeaders]){
                // MARK: - Dashboard title and chip for offer goal
                HStack{
                    Text("Dashboard")
                        .font(.title)
                        .fontWeight(.semibold)
                        .id(DASHBOARD_ID)
                    
                    Spacer()
                    Chip(text: "11 wks to offer goal", chipType: .white)
                }
                
                // MARK: - You are all set
                if showAlert {
                    VStack(alignment: .leading) {
                        HStack {
                            Text("You're all set, \(userName)")
                                .font(.title2)
                                .fontWeight(.semibold)
                            Spacer()
                            Button{
                                withAnimation {
                                    showAlert = false
                                }
                            } label: {
                                Image(systemName: "xmark")
                            }
                        }
                        Text("Your first application is saved. Tap + to paste your next link, and update stages as you hear back.")
                    }
                    .foregroundStyle(.white)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.lookoutAccent)
                    )
                }
                
                // MARK: - Analytic squares
                if showAnalyticSquare{
                    HStack{
                        AnalyticSquare(
                            title: "Applied",
                            count: appliedCount
                        ){
                            vm.filters.insert(.status(.applied))
                        }
                        AnalyticSquare(
                            title: "Interviewing",
                            count: interviewingCount
                        ){
                            vm.filters.insert(.status(.interviewing))
                        }
                        AnalyticSquare(
                            title: "Offers",
                            count: offerCount
                        ){
                            vm.filters.insert(.status(.offer))
                        }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                // MARK: - Reminders
                if showReminders{
                    VStack(alignment: .leading, spacing: 15){
                        HStack{
                            Text("Due Soon")
                                .font(.title2)
                                .fontWeight(.semibold)
                            Text("\(vm.dashboardReminders.count)")
                                .foregroundStyle(.secondary)

                            Spacer()

                            Button {
                                vm.push(.allReminders)
                            } label: {
                                Text("See all")
                                    .font(.headline)
                            }
                            .tint(Color.lookoutAccent)
                        }
                        if vm.dashboardReminders.isEmpty{
                            HStack{
                                Image(systemName: "circle.fill")
                                    .resizable()
                                    .aspectRatio(1, contentMode: .fit)
                                    .frame(width: 50)
                                    .foregroundStyle(.quinary)
                                
                                VStack(alignment: .leading){
                                    Text("No reminders yet")
                                        .fontWeight(.semibold)
                                    
                                    Text("Add one from any application to get a heads-up before it's due")
                                        .foregroundStyle(.secondary)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .padding()
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(.tertiary, style: StrokeStyle(lineWidth: 1, dash: [10]))
                            )
                        } else{
                            
                            let dashboardReminders = vm.dashboardReminders
                            VStack(spacing: 0) {
                                ForEach(Array(dashboardReminders.enumerated()), id: \.element.id) { index, reminder in
                                    // tapping a reminder opens its job's application details
                                    Button {
                                        vm.push(.applicationDetail(id: reminder.jobID))
                                    } label: {
                                        ReminderCard(reminder: reminder)
                                            .padding(.horizontal)
                                            .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)

                                    if index < dashboardReminders.count - 1 {
                                        Divider()
                                    }
                                }
                            }
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay {
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(.gray.opacity(0.3), lineWidth: 1)
                            }
                            
                        }
                        
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                // MARK: - Applications
                VStack(alignment: .leading) {
                    if showApplicationHeading{
                        ApplicationCardTitle(savedCount: savedCount, appliedCount: appliedCount, onlineAssessmentCount: onlineAssessmentCount, interviewingCount: interviewingCount, offerCount: offerCount)
                    } else{
                        FilterCardTitle()
                    }
                }
                Section {
                    // MARK: Application Cards
                    VStack{
                        ForEach($vm.jobs){$job in
                            if vm.getItemFromFilter(job: job) && vm.matchesSearch(job: job){
                                
                                SavedApplicationCard(role: job.role, company: job.company, source: job.source.label, reminder: "Added just now", tagText: job.status.label, isFavorite: $job.isFavorite, id: job.id){
                                    id, cardAction in
                                    
                                    switch cardAction{
                                        
                                    
                                    // select job
                                    case .cardTapped:
                                        vm.push(.applicationDetail(id: id))
                                        
                                        
                                    // add or remove job from favorites list
                                    case .favoriteToggled(let isFavorite):
                                        if isFavorite{
                                            vm.favoriteJobs.append(job)
                                        } else {
                                            vm.favoriteJobs.removeAll { j in
                                                j.id == job.id
                                            }
                                        }
                                        
                                        
                                    }
                                }
                            }
                        }
                        
                    }
                    .frame(maxWidth: .infinity)
                } header: {
                    // MARK: - Search and Filter
                    SearchAndFilter(showFilterSheet: $showFilterSheet)
                        .background(
                            Color.white
                                .ignoresSafeArea(edges: .top)
                                .padding(.horizontal, -16)
                                .frame(height: 95)
                                
                        )
                        .zIndex(1)
                        
                }
                .scrollIndicators(.never)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical)
            .padding(.horizontal)
            .frame(maxHeight: .infinity, alignment: .top)
            .scrollTargetLayout()
        }
        .scrollPosition($scrollPosition)
        .containerRelativeFrame(.horizontal, alignment: .center)
        .scrollClipDisabled()
        .clipShape(Rectangle())
        .scrollIndicators(.hidden)
        // MARK: - Filter Sheet
        .sheet(isPresented: $showFilterSheet) {
            FilterView()
        }
        // MARK: - Filter View
        .onChange(of: vm.isFiltered) { oldValue, newValue in
            withAnimation {
                showAnalyticSquare = !vm.isFiltered
                showReminders = !vm.isFiltered
                showApplicationHeading = !vm.isFiltered
                scrollPosition = ScrollPosition(id: DASHBOARD_ID, anchor: .top)
            }
        }
    }
}

#Preview {
    DashboardFirstRun()
}
