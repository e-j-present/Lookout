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
            let job = Job(role: "My Role", company: "Google", source: .handshake, status: .interviewing)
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
                
                // MARK: - Back Arrow and Favorite Star
//                HStack{
//                    Label {
//                        Text("Dashboard")
//                    } icon: {
//                        Image(systemName: "chevron.left")
//                    }
//                    
//                    
//                    Spacer()
//                    
//                    Image(systemName: "star.fill")
//                }
                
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
                            .tint(.primary)
//                            .confirmationDialog("Update stage", isPresented: $showStageOptions, titleVisibility: .visible) {
//                                ForEach(Array(vm.timelineSteps(for: job).enumerated()), id: \.offset) { index, step in
//                                    Button(step.title) {
//                                        vm.setStage(jobID: job.id, stepIndex: index)
//                                    }
//                                }
//                                Button("Add another interview round") {
//                                    vm.addInterviewRound(jobID: job.id)
//                                }
//                                Button("Cancel", role: .cancel) {}
//                            }
                        }

                        ProgressTimeline(
                            steps: vm.timelineSteps(for: job),
                            currentStep: vm.currentStepIndex(for: job),
                            minimumStepWidth: 45)
                    }
                }
                
                // MARK: - Reminders
                DetailSection {
                    ReminderDetails(reminders: [
                        .init(title: "Prepare for interview", subtitle: "Wed, Oct 15 • 6:00 PM • 1 day before"),
                        .init(title: "Interview 2 with hiring manager", subtitle: "Thu, Oct 16 • 2:00 PM • 1 hour before")
                    ])
                }
                
                // MARK: - Details
                DetailSection {
                    DetailsCard(title: "Details", details: [.init(title: "title", value: "value"), .init(title: "title", value: "value")])
                }
                
                // MARK: - Job Description
                DetailSection {
                    JobDescriptionCard(description: "Job Description")
                }
                
                // MARK: - Materials
                DetailSection {
                    MaterialsCard()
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
//            .border(.black)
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
                NewNoteModel(notes: jobBinding.notes)
                    .presentationDetents([.large])
            }
            .sheet(isPresented: $showStageOptions) {
                UpdateStageModel(job: jobBinding)
                    .presentationDetents([.large])
            }
        }
        
    }
}

struct UpdateStageModel: View {
    @Environment(\.dismiss) private var dismiss
    
    @Binding var job: Job
    
    @State var addReminder: Bool = false
    
    var body: some View {
        VStack(spacing: 20){
            
            // title and close button
            HStack{
                Text("Update Stage")
                    .font(.title)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button{
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                }
                .tint(.primary)
            }
            
            
            VStack(alignment: .leading){
                Text("\(job.company) • \(job.role)")
                    .foregroundStyle(.secondary)
                
                // TODO: Add stage update here
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            Toggle(isOn: $addReminder) {
                Text("Add a reminder for this stage")
            }
            .tint(.primary)
            
            Spacer()
            
            
            CButton(text: "Save", buttonType: .black, fullWidth: true) {
                
                dismiss()
            }
            
            
            
            
            
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .padding()
    }
}

struct NewNoteModel: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var notes: [NoteItem]
    
    @State var selectedType: NoteType = .recruiter
    @State var noteText: String = ""
    
    var body: some View {
        VStack(spacing: 20){
            
            // title and close button
            HStack{
                Text("New Note")
                    .font(.title)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button{
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                }
                .tint(.primary)
            }
            
            
            
            //type
            VStack(alignment: .leading){
                Text("Type")
                
                FlowLayout{
                    ForEach(NoteType.allCases, id: \.self){ type in
                        Chip(text: type.label, chipType: selectedType.label == type.label ? .black : .white){
                            selectedType = type
                        }
                    }
                }
            }
            
            // round drop down
            if selectedType == .interviewRound{
                VStack{
                    Text("Round")
                    
                    // TODO: use CDropDown to add the round but the options should be based on how many interivews are currently added in the job
                }
            }
            
            // note
            VStack(alignment: .leading){
                Text("Note")
                
                TextField("TextField", text: $noteText, axis: .vertical)
                    .frame(minHeight: 150, alignment: .top)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(.white)
                            .stroke(.primary, lineWidth: 2)
                    )
                    .lineLimit(1...10)
                
            }
            
            Spacer()
            
            CButton(text: "Save note", buttonType: .black, fullWidth: true) {
                notes.append(NoteItem(
                    tag: selectedType.label,
                    date: "Today",
                    notes: noteText))
                dismiss()
            }
            
            
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .padding()
    }
}

#Preview {
    ApplicationDetailPage(id: UUID())
//    NewNoteModel(notes: .constant([]))
//    UpdateStageModel(job: .constant(Job(role: "Software", company: "Google", source: .handshake, status: .applied)))
}
