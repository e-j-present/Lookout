//
//  ApplicationCardTitle.swift
//  Lookout
//

import SwiftUI

// MARK: - Application Card Title
struct ApplicationCardTitle: View {
    
    let vm = ViewModel.shared
    
    @State var savedCount: Int
    @State var appliedCount: Int
    @State var onlineAssessmentCount: Int
    @State var interviewingCount: Int
    @State var offerCount: Int
    
    var body: some View {
        HStack{
            Text("Applications")
                .font(.title2)
                .fontWeight(.semibold)
            Text("\(vm.filteredJobs.count)")
                .foregroundStyle(.secondary)
        }
        
        ScrollView(.horizontal) {
            HStack{
                Chip(text: "All   \(vm.jobs.filter { $0.status != .closed }.count)", chipType: .black)
                Chip(text: "Saved   \(savedCount)", chipType: .white){
                    vm.filters.insert(.status(.saved))
                }
                Chip(text: "Applied   \(appliedCount)", chipType: .white){
                    vm.filters.insert(.status(.applied))
                }
                Chip(text: "Online assessment   \(onlineAssessmentCount)", chipType: .white){
                    vm.filters.insert(.status(.onlineAssessment))
                }
                Chip(text: "Interviewed   \(interviewingCount)", chipType: .white){
                    vm.filters.insert(.status(.interviewing))
                }
                Chip(text: "Offers   \(offerCount)", chipType: .white){
                    vm.filters.insert(.status(.offer))
                }
            }
        }
    }
}
