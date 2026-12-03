//
//  EditApplication.swift
//  Lookout
//
//  Created by Ethan Present on 12/2/26.
//

import SwiftUI

struct EditApplication: View {
    
    /// id of the job being edited. The job is looked up in the view model when saving.
    let id: UUID
    
    let vm = ViewModel.shared
    
    /// "Other" in the source dropdown. Choosing it shows a text field to name the source.
    private let otherSourceLabel = JobSource.other(nil).label
    private var sourceOptions: [String] { JobSource.allCases.map(\.label) }
    
    /// false when the job hasn't been applied to yet (still "Saved"), so there is no applied date to edit
    private let canEditAppliedDate: Bool
    
    // Draft values copied from the job when the screen opens.
    // Nothing is written to the job until Save, so Cancel discards any changes.
    @State private var companyText: String
    @State private var roleText: String
    @State private var linkText: String
    @State private var sourceSelection: String?
    @State private var otherSourceText: String
    @State private var appliedDate: Date
    @State private var deadline: Date?
    @State private var descriptionText: String
    
    @State private var showAppliedPicker = false
    @State private var showDeadlinePicker = false
    
    init(id: UUID) {
        self.id = id
        
        let job = ViewModel.shared.jobs.first(where: { $0.id == id })
        _companyText = State(initialValue: job?.company ?? "")
        _roleText = State(initialValue: job?.role ?? "")
        _linkText = State(initialValue: job?.link ?? "")
        _descriptionText = State(initialValue: job?.description ?? "")
        _deadline = State(initialValue: job?.deadline)
        
        // source
        if case .other(let name)? = job?.source {
            _sourceSelection = State(initialValue: JobSource.other(nil).label)
            _otherSourceText = State(initialValue: name ?? "")
        } else {
            _sourceSelection = State(initialValue: job?.source.label)
            _otherSourceText = State(initialValue: "")
        }
        
        // applied date. Jobs that were applied to but have no date yet fall back to when they were created.
        canEditAppliedDate = job?.hasReachedApplied ?? false
        _appliedDate = State(initialValue: job?.appliedDate ?? job?.createdAt ?? Date())
    }
    
    private func save() {
        guard let index = vm.jobs.firstIndex(where: { $0.id == id }) else {
            vm.pop()
            return
        }
        
        vm.jobs[index].company = companyText
        vm.jobs[index].role = roleText
        vm.jobs[index].link = linkText
        vm.jobs[index].description = descriptionText
        // also moves (or removes) the deadline reminder
        vm.updateDeadline(jobID: id, deadline: deadline)
        
        // source
        if sourceSelection == otherSourceLabel {
            let name = otherSourceText.trimmingCharacters(in: .whitespaces)
            vm.jobs[index].source = name.isEmpty ? .other(nil) : JobSource.stringToJobSource(name)
        } else if let selection = sourceSelection,
                  let source = JobSource.allCases.first(where: { $0.label == selection }) {
            vm.jobs[index].source = source
        }
        
        // applied date. Like in the update stage screen, an applied date earlier than the saved date moves the saved date back.
        if canEditAppliedDate {
            vm.jobs[index].appliedDate = appliedDate
            let saved = vm.jobs[index].stageDates[.saved] ?? vm.jobs[index].createdAt
            if appliedDate < saved {
                vm.jobs[index].stageDates[.saved] = appliedDate
            }
        }
        
        vm.pop()
    }
    
    /// a tappable box that shows the current value of a date
    private func dateBox(text: String, isPlaceholder: Bool = false, isEnabled: Bool = true, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(text)
                .foregroundStyle(isPlaceholder || !isEnabled ? .secondary : .primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(.tertiary, lineWidth: 1)
                }
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
    }
    
    var body: some View {
        VStack(spacing: 20){
            
            ScrollView {
                VStack(spacing: 20) {
                    CTextField(label: "Company", placeholder: "", text: $companyText, inputType: .genericText)
                    
                    CTextField(label: "Role", placeholder: "", text: $roleText, inputType: .genericText)
                    
                    CTextField(label: "Link", placeholder: "", text: $linkText, inputType: .url)
                    
                    // MARK: Source
                    VStack(alignment: .leading) {
                        Text("Source")
                        
                        CDropDown(
                            options: sourceOptions,
                            selection: $sourceSelection,
                            placeholder: "Select a source")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .zIndex(1)
                    
                    // lets the user name the source when they pick "Other"
                    if sourceSelection == otherSourceLabel {
                        CTextField(label: "Other source", placeholder: "Name the source", text: $otherSourceText, inputType: .genericText)
                    }
                    
                    // MARK: Dates
                    HStack(alignment: .top, spacing: 16) {
                        VStack(alignment: .leading) {
                            Text("Date applied")
                            
                            dateBox(
                                text: canEditAppliedDate
                                    ? appliedDate.formatted(.dateTime.month(.abbreviated).day())
                                    : "Not applied yet",
                                isEnabled: canEditAppliedDate
                            ) {
                                showAppliedPicker = true
                            }
                            .popover(isPresented: $showAppliedPicker) {
                                // an application can't have been sent in the future
                                DatePicker(
                                    "",
                                    selection: $appliedDate,
                                    in: Date.distantPast...Date(),
                                    displayedComponents: [.date])
                                .datePickerStyle(.graphical)
                                .labelsHidden()
                                .padding()
                                .frame(width: 340)
                                .presentationCompactAdaptation(.popover)
                            }
                        }
                        
                        VStack(alignment: .leading) {
                            Text("Deadline")
                            
                            dateBox(
                                text: deadline?.formatted(.dateTime.month(.abbreviated).day()) ?? "Add deadline",
                                isPlaceholder: deadline == nil
                            ) {
                                if deadline == nil { deadline = Date() }
                                showDeadlinePicker = true
                            }
                            .popover(isPresented: $showDeadlinePicker) {
                                VStack(spacing: 8) {
                                    DatePicker(
                                        "",
                                        selection: Binding(
                                            get: { deadline ?? Date() },
                                            set: { deadline = $0 }),
                                        displayedComponents: [.date])
                                    .datePickerStyle(.graphical)
                                    .labelsHidden()
                                    
                                    // the deadline is optional
                                    Button("Remove deadline", role: .destructive) {
                                        deadline = nil
                                        showDeadlinePicker = false
                                    }
                                }
                                .padding()
                                .frame(width: 340)
                                .presentationCompactAdaptation(.popover)
                            }
                        }
                    }
                    
                    // MARK: Job description
                    VStack(alignment: .leading){
                        Text("Job description")
                        
                        TextField("TextField", text: $descriptionText, axis: .vertical)
                            .frame(minHeight: 100, alignment: .top)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(.white)
                                    .stroke(.quaternary, lineWidth: 2)
                            )
                            .lineLimit(4)
                    }
                }
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
            
            CButton(text: "Delete application", buttonType: .destructive, fullWidth: true) {
                
            }
            
            
        }
        .navigationBarBackButtonHidden(true)
        .navigationTitle("Edit application")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button{
                    vm.pop()
                } label: {
                    Text("Cancel")
                }
            }
            
            ToolbarItem(placement: .topBarTrailing) {
                Button{
                    save()
                } label: {
                    Text("Save")
                }
                // company and role are required
                .disabled(companyText.trimmingCharacters(in: .whitespaces).isEmpty
                          || roleText.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .padding()
    }
}

#Preview {
    EditApplication(id: UUID())
}
