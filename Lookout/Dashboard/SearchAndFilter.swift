//
//  SearchAndFilter.swift
//  Lookout
//

import SwiftUI

// MARK: - Search and Filter Struct
struct SearchAndFilter: View {
    
    @Bindable var vm = ViewModel.shared
    @Binding var showFilterSheet: Bool
    
    var body: some View {
        HStack{
            // MARK: Search
            HStack{
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.tertiary)
                TextField("Search company, role, or source", text: $vm.searchText)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                
                if !vm.searchText.isEmpty {
                    Button{
                        vm.searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(Color(.tertiaryLabel))
                    }
                }
            }
            .padding()
            .frame(maxHeight: .infinity)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(.tertiary, lineWidth: 1)
            )
            // MARK: Filter
            Button{
                showFilterSheet = true
            } label: {
                Image(systemName: "line.3.horizontal.decrease")
                    .padding()
                    .foregroundStyle(vm.hasFilters ? Color.white : Color.lookoutAccent)
                    .frame(maxHeight: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(vm.hasFilters ? Color.lookoutAccent : Color.white)
                            .stroke(vm.hasFilters ? Color.clear : Color(.tertiaryLabel), lineWidth: 1)
                    )
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}
