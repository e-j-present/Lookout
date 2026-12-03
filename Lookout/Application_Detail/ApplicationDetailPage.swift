//
//  ApplicationDetailPage.swift
//  Lookout
//
//

import SwiftUI

struct DetailSection<Content: View>: View{
    
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View{
        ZStack{
            content
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .stroke(.gray, lineWidth: 1)
        )
        
    }
}

struct ApplicationDetailPage: View {
    
    let id: UUID
    
    @Bindable var vm = ViewModel.shared
    
    @State var showNewNoteModel = false
    @State var showStageOptions = false
    @State var showMateralsModal = false
    @State var showReminderModal = false
    /// the reminder being edited. nil when the edit sheet is closed
    @State var editingReminder: Reminder? = nil
    /// the reminder waiting for the user to confirm its deletion
    @State var reminderToDelete: Reminder? = nil
    
    @Environment(\.dismiss) private var dismiss


    init(id: UUID) {
        self.id = id
    }

    var body: some View {
        // Look the job up live so edits made through the binding are written back to vm.jobs
        if let index = vm.jobs.firstIndex(where: { $0.id == id }) {
            content(job: $vm.jobs[index])
        } else {
//            Text("Application not found")
            let job = Job(role: "My Role", company: "Google", source: .handshake, status: .interviewing, stageDates: [.applied: Date()])
            content(job: Binding(
                get: {
                    return job
                }, set: { j, _ in
                    
                }
            ))
        }
    }

    /// `jobBinding` points at the job inside `vm.jobs`. To edit a property, write e.g. `jobBinding.wrappedValue.status = .applied`
    /// or pass `jobBinding.status` to a control that takes a Binding.
    @ViewBuilder
    private func content(job jobBinding: Binding<Job>) -> some View {
        let job = jobBinding.wrappedValue
        ScrollView {
            
            
            VStack{
                
                // MARK: - Title
                DetailSection {
                    
                    DetailsTitleCard(
                        jobRole: job.role,
                        company: job.company,
                        source: job.source,
                        status: job.status,
                        isFavorite: jobBinding.isFavorite)
                }
                
                // MARK: - Stage
                DetailSection {
                    VStack {
                        HStack{
                            Text("Stage")
                                .font(.title3)
                                .fontWeight(.semibold)
                            Spacer()
                            Button{
                                showStageOptions = true
                            } label: {
                                Text("Update")
                                    .font(.headline)
                            }
                            .tint(Color.lookoutAccent)
                        }

                        ProgressTimeline(
                            steps: vm.timelineSteps(for: job),
                            currentStep: vm.currentStepIndex(for: job),
                            minimumStepWidth: 45)

                        // MARK: Next event
                        if let next = vm.nextEvent(for: job) {
                            let day = next.date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
                            let time = next.date.formatted(date: .omitted, time: .shortened)

                            Text("Next: \(next.title) · \(day) · \(time)")
                                .font(.callout)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color(.systemGray6))
                                )
                                .padding(.top, 8)
                        }
                    }
                }
                
                // MARK: - Reminders
                DetailSection {
                    // every reminder for this job, including ones that are long overdue
                    ReminderDetails(reminders: job.reminders
                        .sorted { $0.date < $1.date }
                        .map { ReminderItem(id: $0.id, title: $0.title, subtitle: $0.detailSubtitle) },
                    onAdd: {
                        showReminderModal = true
                    },
                    // tap to edit or delete, swipe to delete
                    onReminderTap: { item in
                        editingReminder = job.reminders.first { $0.id == item.id }
                    },
                    onDelete: { item in
                        reminderToDelete = job.reminders.first { $0.id == item.id }
                    })
                }
                
                // MARK: - Details
                DetailSection {
                    DetailsCard(
                        title: "Details",
                        details: [
                            .init(title: "Source", value: job.source.label),
                            .init(title: "Date applied", value: job.appliedDate?.formatted(.dateTime.month(.abbreviated).day(.twoDigits).year()) ?? "Not applied yet"),
                            .init(title: "Application deadline", value: job.deadline?.formatted(.dateTime.month(.abbreviated).day(.twoDigits).year()) ?? "Click edit to set"),
                            .init(title: "Added", value: job.createdAt.formatted(.dateTime.month(.abbreviated).day(.twoDigits).year())),
                        ])
                }
                
                // MARK: - Job Description
                DetailSection {
                    JobDescriptionCard(description: job.description)
                }
                
                // MARK: - Materials
                DetailSection {
                    MaterialsCard(materials: job.materials){
                        showMateralsModal = true
                    }
                }
                
                // MARK: - Notes
                DetailSection {
                    NotesCard(notes: job.notes) {
                        showNewNoteModel = true
                    }
                }
                
                
                
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .padding()
            .navigationBarBackButtonHidden(true)
            .toolbar{
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                                .fontWeight(.semibold)
                            Text("Dashboard")
                        }
                    }
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button{
                        vm.push(.editApplication(id: id))
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "pencil")
                                .fontWeight(.semibold)
                            Text("Edit")
                        }
                    }
                }
                
            }
            .sheet(isPresented: $showNewNoteModel) {
                NewNoteModal(
                    notes: jobBinding.notes,
                    interviewRounds: vm.interviewStepCount(for: job),
                    currentRound: job.status == .interviewing ? job.interviewRound : 1)
                    .presentationDetents([.large])
            }
            .sheet(isPresented: $showStageOptions) {
                UpdateStageModal(job: jobBinding)
                    .presentationDetents([.large])
            }
            .sheet(isPresented: $showMateralsModal) {
                MatieralsModal(materials: jobBinding.materials)
                    .presentationDetents([.large])
            }
            .sheet(isPresented: $showReminderModal) {
                ReminderModal(jobID: id)
                    .presentationDetents([.large])
            }
            .alert(
                "Delete this reminder?",
                isPresented: Binding(
                    get: { reminderToDelete != nil },
                    set: { if !$0 { reminderToDelete = nil } })
            ) {
                Button("Delete reminder", role: .destructive) {
                    if let reminder = reminderToDelete {
                        withAnimation {
                            vm.deleteReminder(jobID: id, reminderID: reminder.id)
                        }
                    }
                    reminderToDelete = nil
                }
                Button("Cancel", role: .cancel) {
                    reminderToDelete = nil
                }
            } message: {
                Text("This can't be undone.")
            }
            .sheet(item: $editingReminder) { reminder in
                ReminderModal(jobID: id, reminder: reminder)
                    .presentationDetents([.large])
            }
        }
        
    }
}


#Preview {
    ApplicationDetailPage(id: UUID())
}
