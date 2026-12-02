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
                NewNoteModel(
                    notes: jobBinding.notes,
                    interviewRounds: vm.interviewStepCount(for: job),
                    currentRound: job.status == .interviewing ? job.interviewRound : 1)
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

    let vm = ViewModel.shared

    @State var addReminder: Bool = false

    // Draft values. Nothing is written to the job until Save is tapped,
    // so closing with the X or swiping the sheet away discards them.
    /// index of the selected row (see the row layout below; closed is one past the last timeline step)
    @State private var selectedStep: Int
    /// number of interview rounds in the draft
    @State private var roundCount: Int
    /// draft dates for each stage
    @State private var draftDates: [StageKey: Date]
    /// the stage whose date picker is currently open
    @State private var editingKey: StageKey? = nil
    @State private var showCloseConfirmation = false

    init(job: Binding<Job>) {
        _job = job

        let current = job.wrappedValue
        let model = ViewModel.shared
        let rounds = model.interviewStepCount(for: current)
        let selected = current.status == .closed
            ? 4 + rounds
            : model.currentStepIndex(for: current)

        _roundCount = State(initialValue: rounds)
        _selectedStep = State(initialValue: selected)
        // stages the job already reached but has no date for fall back to when the application was created
        _draftDates = State(initialValue: Self.reconcile(
            current.stageDates,
            selected: selected,
            rounds: rounds,
            defaultDate: current.createdAt,
            createdAt: current.createdAt))
    }

    // MARK: - Draft helpers
    // Row layout: 0 Saved, 1 Applied, 2 OA, 3...(2+rounds) Interview(s), (3+rounds) Offer, (4+rounds) Closed
    private var offerIndex: Int { 3 + roundCount }
    private var closedIndex: Int { 4 + roundCount }
    private var lastInterviewIndex: Int { 2 + roundCount }

    private func isCompleted(_ index: Int) -> Bool {
        // a closed application never reached the offer stage
        if selectedStep == closedIndex && index == offerIndex { return false }
        return index < selectedStep
    }

    /// The stage key for a row, or nil for rows without one.
    private func stageKey(for index: Int) -> StageKey? {
        switch index {
        case 0: return .saved
        case 1: return .applied
        case 2: return .onlineAssessment
        case 3...lastInterviewIndex: return .interview(index - 2)
        case offerIndex: return .offer
        case closedIndex: return .closed
        default: return nil
        }
    }

    /// Selects a row and updates the draft dates to match:
    /// stages that were reached get a date if they have none, and "happened" dates for stages not reached are cleared.
    private func select(_ index: Int) {
        selectedStep = index
        draftDates = Self.reconcile(
            draftDates,
            selected: index,
            rounds: roundCount,
            defaultDate: Date(),
            createdAt: job.createdAt)
    }

    /// Fills in and clears the "happened" dates (saved, applied, offer) and fills the online assessment date for the selected stage.
    /// - Saved always has a date (when the application was created).
    /// - The selected stage gets `defaultDate` if it has none, earlier skipped stages get `createdAt`.
    /// - Applied and offer dates for stages that haven't been reached are removed. Closed has no date.
    /// Scheduled dates (online assessment and interviews) are never changed here.
    private static func reconcile(
        _ dates: [StageKey: Date],
        selected: Int,
        rounds: Int,
        defaultDate: Date,
        createdAt: Date
    ) -> [StageKey: Date] {
        var result = dates
        let offer = 3 + rounds
        let closed = 4 + rounds

        if result[.saved] == nil {
            result[.saved] = createdAt
        }
        if selected >= 1 && result[.applied] == nil {
            result[.applied] = selected == 1 ? defaultDate : createdAt
        }
        // online assessment works like saved/applied: reaching it, or skipping past it, gives it a date
        if selected >= 2 && selected < closed && result[.onlineAssessment] == nil {
            result[.onlineAssessment] = selected == 2 ? defaultDate : createdAt
        }
        if selected == offer && result[.offer] == nil {
            result[.offer] = defaultDate
        }

        if selected < 1 { result[.applied] = nil }
        if selected < offer { result[.offer] = nil }

        return result
    }

    /// Sets a date. If it is earlier than the saved date, the saved date moves back with it.
    private func setDate(_ key: StageKey, _ date: Date) {
        draftDates[key] = date
        if key != .saved, let saved = draftDates[.saved], date < saved {
            draftDates[.saved] = date
        }
    }

    private func addRound() {
        roundCount += 1
        select(lastInterviewIndex)
    }

    /// Removes the last interview round from the draft (only allowed while there are 2+).
    private func removeLastRound() {
        guard roundCount > 1 else { return }
        let removedIndex = lastInterviewIndex
        draftDates[.interview(roundCount)] = nil
        roundCount -= 1

        var newSelection = selectedStep
        if selectedStep == removedIndex {
            newSelection = removedIndex - 1
        } else if selectedStep > removedIndex {
            newSelection -= 1
        }
        select(newSelection)
    }

    private func save() {
        if selectedStep == closedIndex && job.status != .closed {
            showCloseConfirmation = true
        } else {
            commit()
        }
    }

    private func commit() {
        vm.setStage(jobID: job.id, stepIndex: selectedStep, rounds: roundCount, dates: draftDates)
        dismiss()
    }

    // MARK: - Dates
    private func dateText(_ date: Date, key: StageKey) -> String {
        let day = date.formatted(.dateTime.month(.abbreviated).day())
        if key.isScheduled {
            return "\(day) · \(date.formatted(date: .omitted, time: .shortened))"
        }
        return day
    }

    private func editingBinding(_ key: StageKey) -> Binding<Bool> {
        Binding(
            get: { editingKey == key },
            set: { isShowing in
                if !isShowing && editingKey == key { editingKey = nil }
            })
    }

    @ViewBuilder
    private func datePicker(for key: StageKey) -> some View {
        // dates for things that already happened can't be in the future
        let range = Date.distantPast...(key.isScheduled ? Date.distantFuture : Date())

        VStack(spacing: 8) {
            DatePicker(
                "",
                selection: Binding(
                    get: { draftDates[key] ?? Date() },
                    set: { setDate(key, $0) }),
                in: range,
                displayedComponents: key.isScheduled ? [.date, .hourAndMinute] : [.date])
            .datePickerStyle(.graphical)
            .labelsHidden()

            // online assessment and interview dates are optional
            if key.isScheduled {
                Button("Remove date", role: .destructive) {
                    draftDates[key] = nil
                    editingKey = nil
                }
            }
        }
        .padding()
        .frame(width: 340)
        .presentationCompactAdaptation(.popover)
    }

    /// The tappable date (or "Add date") shown on the right of a row.
    @ViewBuilder
    private func dateButton(for key: StageKey, subtitle: String?) -> some View {
        if let date = draftDates[key] {
            Button {
                editingKey = key
            } label: {
                Text(dateText(date, key: key))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .buttonStyle(.borderless)
            .popover(isPresented: editingBinding(key)) {
                datePicker(for: key)
            }
        } else if key.isScheduled {
            Button {
                setDate(key, Date())
                editingKey = key
            } label: {
                Text("Add date")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .underline()
            }
            .buttonStyle(.borderless)
            .popover(isPresented: editingBinding(key)) {
                datePicker(for: key)
            }
        } else if let subtitle {
            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Rows
    @ViewBuilder
    private func stageRow(index: Int, title: String, subtitle: String? = nil, showsRemove: Bool = false) -> some View {
        let isSelected = selectedStep == index
        let completed = isCompleted(index)

        HStack(spacing: 12) {
            ZStack {
                if isSelected {
                    Circle().fill(.primary)
                    Circle().fill(.background).frame(width: 8, height: 8)
                } else if completed {
                    Circle().fill(.quinary)
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .semibold))
                } else {
                    Circle().strokeBorder(.tertiary, lineWidth: 1.5)
                }
            }
            .frame(width: 28, height: 28)

            Text(title)
                .font(.title3)
                .fontWeight(isSelected ? .semibold : .regular)
                .foregroundStyle(completed ? .secondary : .primary)
                .lineLimit(1)

            Spacer()

            if let key = stageKey(for: index), key != .closed {
                dateButton(for: key, subtitle: subtitle)
                    .layoutPriority(1)
            } else if let subtitle {
                // closed has no date, just a short description
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            if showsRemove {
                Button {
                    removeLastRound()
                } label: {
                    Image(systemName: "minus.circle")
                        .font(.title3)
                }
                .tint(.secondary)
                .buttonStyle(.borderless)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
        .contentShape(Rectangle())
        .onTapGesture {
            select(index)
        }
    }

    private var stageRows: some View {
        let steps = vm.timelineSteps(rounds: roundCount)

        return VStack(spacing: 0) {
            // Saved ... last interview
            ForEach(0...lastInterviewIndex, id: \.self) { index in
                stageRow(
                    index: index,
                    title: steps[index].title,
                    showsRemove: roundCount > 1 && index == lastInterviewIndex)
                Divider()
            }

            // add interview
            HStack(spacing: 12) {
                Image(systemName: "plus")
                    .font(.system(size: 12, weight: .semibold))
                    .frame(width: 28, height: 28)
                    .background(Circle().fill(.quinary))
                Text("Add Interview \(roundCount + 1)")
                    .font(.title3)
                    .fontWeight(.semibold)
                Spacer()
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
            .onTapGesture {
                addRound()
            }
            Divider()

            stageRow(index: offerIndex, title: "Offer")
            Divider()
            stageRow(index: closedIndex, title: "Closed", subtitle: "Rejected, withdrew, or not interested")
        }
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(.gray.opacity(0.3), lineWidth: 1)
        }
    }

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

                // only the stage table scrolls, so the title, reminder toggle and Save stay on screen
                ScrollView {
                    stageRows
                        .padding(.top, 8)
                }
                .scrollIndicators(.hidden)
                .scrollBounceBehavior(.basedOnSize)

                Text("Tap a date to change it.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Toggle(isOn: $addReminder) {
                Text("Add a reminder for this stage")
            }
            .tint(.primary)

            Spacer()


            CButton(text: "Save", buttonType: .black, fullWidth: true) {
                save()
            }

        }
        .frame(maxHeight: .infinity, alignment: .top)
        .padding()
        .confirmationDialog("Close this application?", isPresented: $showCloseConfirmation, titleVisibility: .visible) {
            Button("Close application", role: .destructive) {
                commit()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("It will be hidden from your main list. You can still find it with the Closed filter.")
        }
    }
}

struct NewNoteModel: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var notes: [NoteItem]
    /// Number of interviews the job currently has. The round dropdown offers 1 through this number plus one.
    let interviewRounds: Int
    
    @State var selectedType: NoteType = .recruiter
    @State var noteText: String = ""
    @State private var selectedRound: String?
    
    init(notes: Binding<[NoteItem]>, interviewRounds: Int, currentRound: Int = 1) {
        _notes = notes
        self.interviewRounds = interviewRounds
        _selectedRound = State(initialValue: "Interview \(min(max(currentRound, 1), interviewRounds + 1))")
    }
    
    /// "Interview 1" ... "Interview N+1", where N is how many interviews the job has
    private var roundOptions: [String] {
        (1...(interviewRounds + 1)).map { "Interview \($0)" }
    }
    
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
                VStack(alignment: .leading){
                    Text("Round")
                    
                    CDropDown(
                        options: roundOptions,
                        selection: $selectedRound,
                        placeholder: "Select a round")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .zIndex(1)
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
                    // interview notes are tagged with the round, e.g. "Interview 2"
                    tag: selectedType == .interviewRound ? (selectedRound ?? selectedType.label) : selectedType.label,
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
