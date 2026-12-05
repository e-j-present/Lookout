//
//  ViewModel+Filtering.swift
//  Lookout
//

import Foundation

// Search text, status/source filters and favorites: which jobs show on the dashboard.
extension ViewModel {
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
}
