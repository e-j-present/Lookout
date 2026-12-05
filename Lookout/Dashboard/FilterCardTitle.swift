//
//  FilterCardTitle.swift
//  Lookout
//

import SwiftUI

// MARK: Filter Card Title
struct FilterCardTitle: View {
    
    @Bindable var vm = ViewModel.shared
    
    var body: some View {
        FlowLayout{
            ForEach(Array(vm.filters), id: \.self){ filter in
                
                Chip(text: filter.label, chipType: .black, trailingImage: Image(systemName: "xmark")){
                    vm.filters.remove(filter)
                }
                    .font(.default)
            }
            if vm.showFavorites{
                Chip(text: "Favorites", chipType: .black, leadingImage: Image(systemName: "star.fill"), trailingImage: Image(systemName: "xmark")) {
                    vm.showFavorites = false
                }
            }
            if !vm.filters.isEmpty{
                VStack {
                    Spacer()
                    Button{
                        vm.clearFilters()
                    } label: {
                        Text("Clear All")
                            .font(.headline)
                            .foregroundStyle(Color.lookoutAccent)
                    }
                    Spacer()
                }
            }
        }
        Text("\(vm.filteredJobs.count) applilcations")
            .foregroundStyle(.secondary)
            .fontWeight(.medium)
            .padding(.top, 8)
            .padding(.bottom, -6)
    }
}
