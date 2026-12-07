//
//  EditApplication.swift
//  Lookout
//
import SwiftUI
struct EditApplication: View {
    // id of the job being edited.
    let id: UUID
    let vm = ViewModel.shared
    
    // "Other" in the source dropdown. Choosing it shows a text field to name the source.
    private let otherSourceLabel = JobSource.other(nil).label
    private var sourceOptions: [String] { JobSource.allCases.map(\.label) }
    
    // false when the job hasn't been applied to yet (still "Saved"), so there is no applied date to edit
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
    @State private var showDeleteConfirmation = false
    
    // state starting values depend on the job lookup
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
        let draft = ApplicationDraft(
            company: companyText,
            role: roleText,
            link: linkText,
            description: descriptionText,
            deadline: deadline,
            sourceSelection: sourceSelection,
            otherSourceName: otherSourceText,
            appliedDate: canEditAppliedDate ? appliedDate : nil)

        vm.updateApplication(jobID: id, draft: draft)
        vm.pop()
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
                            
                            DateBox(
                                text: canEditAppliedDate
                                    ? appliedDate.formatted(.dateTime.month(.abbreviated).day())
                                    : "Not applied yet",
                                isEnabled: canEditAppliedDate
                            ) {
                                showAppliedPicker = true
                            }
                            .popover(isPresented: $showAppliedPicker) {
                                // an application can't have been sent in the future
                                DatePickerPopover(selection: $appliedDate, range: Date.distantPast...Date())
                            }
                        }
                        
                        VStack(alignment: .leading) {
                            Text("Deadline")
                            
                            DateBox(
                                text: deadline?.formatted(.dateTime.month(.abbreviated).day()) ?? "Add deadline",
                                isPlaceholder: deadline == nil
                            ) {
                                if deadline == nil { deadline = Date() }
                                showDeadlinePicker = true
                            }
                            .popover(isPresented: $showDeadlinePicker) {
                                // the deadline is optional
                                DatePickerPopover(
                                    selection: Binding(
                                        get: { deadline ?? Date() },
                                        set: { deadline = $0 }),
                                    removeTitle: "Remove deadline",
                                    onRemove: {
                                        deadline = nil
                                        showDeadlinePicker = false
                                    })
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
                showDeleteConfirmation = true
            }
        }
        .alert("Delete this application?", isPresented: $showDeleteConfirmation) {
            Button("Delete", role: .destructive) {
                // also takes this screen and the detail page off the navigation stack
                vm.deleteJob(id: id)
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will permanently delete the application, including its notes, reminders and materials. This action cannot be undone.")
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
