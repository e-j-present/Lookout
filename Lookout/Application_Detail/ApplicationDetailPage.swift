//
//  ApplicationDetailPage.swift
//  Lookout
//
//

import SwiftUI
import UniformTypeIdentifiers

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
                    ]){
                        showReminderModal = true
                    }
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
            .sheet(isPresented: $showMateralsModal) {
                MatieralsModal(materials: jobBinding.materials)
                    .presentationDetents([.large])
            }
            .sheet(isPresented: $showReminderModal) {
                ReminderModal()
                    .presentationDetents([.large])
            }
        }
        
    }
}

struct ReminderModal: View {
    @Environment(\.dismiss) private var dismiss
    
    /// how long before the reminder's date and time the user wants to be notified
    private enum NotifyOption: CaseIterable {
        case atTime, hourBefore, dayBefore
        
        var label: String {
            switch self {
            case .atTime: return "At time"
            case .hourBefore: return "1 hour before"
            case .dayBefore: return "1 day before"
            }
        }
    }
    
    private let presets = ["Take online assessment", "Prepare for interview", "Follow up", "Application deadline"]
    
    @State private var title: String = ""
    @State private var date = Date()
    @State private var time = Date()
    @State private var notify: NotifyOption = .dayBefore
    
    @State private var showDatePicker = false
    @State private var showTimePicker = false
    
    /// a tappable box that shows the current value of the date or time
    private func pickerBox(text: String, isPresented: Binding<Bool>) -> some View {
        Button {
            isPresented.wrappedValue = true
        } label: {
            Text(text)
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(.tertiary, lineWidth: 1)
                }
        }
        .buttonStyle(.plain)
    }
    
    var body: some View {
        VStack(spacing: 20){

            // title and close button
            HStack{
                Text("New reminder")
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
            
            // what
            VStack(alignment: .leading, spacing: 8){
                Text("What")
                
                TextField("What do you want to be reminded about?", text: $title)
                    .padding()
                    .overlay {
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(.primary, lineWidth: 1.5)
                    }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            // quick picks that fill in the title
            FlowLayout{
                ForEach(presets, id: \.self){ label in
                    Chip(text: label, chipType: title == label ? .black : .white){
                        title = label
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            // date and time
            HStack(alignment: .top, spacing: 16){
                VStack(alignment: .leading, spacing: 8){
                    Text("Date")
                    
                    pickerBox(
                        text: date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()),
                        isPresented: $showDatePicker)
                    .popover(isPresented: $showDatePicker) {
                        DatePicker("", selection: $date, displayedComponents: [.date])
                            .datePickerStyle(.graphical)
                            .labelsHidden()
                            .padding()
                            .frame(width: 340)
                            .presentationCompactAdaptation(.popover)
                    }
                }
                
                VStack(alignment: .leading, spacing: 8){
                    Text("Time")
                    
                    pickerBox(
                        text: time.formatted(date: .omitted, time: .shortened),
                        isPresented: $showTimePicker)
                    .popover(isPresented: $showTimePicker) {
                        DatePicker("", selection: $time, displayedComponents: [.hourAndMinute])
                            .datePickerStyle(.wheel)
                            .labelsHidden()
                            .padding()
                            .presentationCompactAdaptation(.popover)
                    }
                }
            }
            
            // notify me
            VStack(alignment: .leading, spacing: 8){
                Text("Notify me")
                
                FlowLayout{
                    ForEach(NotifyOption.allCases, id: \.self){ option in
                        Chip(text: option.label, chipType: notify == option ? .black : .white){
                            notify = option
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Spacer()

            // TODO: actually create the reminder. For now this only closes the screen.
            CButton(text: "Save reminder", buttonType: .black, fullWidth: true) {
                dismiss()
            }

        }
        .frame(maxHeight: .infinity, alignment: .top)
        .padding()
    }
}

struct MatieralsModal: View {
    @Environment(\.dismiss) private var dismiss

    /// the materials attached to the job (at most one resume and one cover letter)
    @Binding var materials: [Material]

    let vm = ViewModel.shared

    // Draft selection. Nothing is written to the job until Save is tapped.
    @State private var selectedResumeID: UUID?
    @State private var selectedCoverLetterID: UUID?

    /// which "Upload new ..." button opened the file picker
    @State private var uploadType: MaterialType = .resume
    @State private var showFileImporter = false

    init(materials: Binding<[Material]>) {
        _materials = materials

        let attached = materials.wrappedValue
        _selectedResumeID = State(initialValue: attached.first(where: { $0.type == .resume })?.id)
        _selectedCoverLetterID = State(initialValue: attached.first(where: { $0.type == .coverLetter })?.id)
    }

    // MARK: - Helpers
    /// every uploaded file of the given type
    private func options(for type: MaterialType) -> [Material] {
        vm.uploadedMaterials.filter { $0.type == type }
    }

    private func selection(for type: MaterialType) -> Binding<UUID?> {
        type == .resume ? $selectedResumeID : $selectedCoverLetterID
    }

    /// Adds the picked file to the uploaded materials and selects it.
    private func handleImport(_ result: Result<URL, Error>) {
        guard case .success(let url) = result else { return }

        let material = Material(title: url.lastPathComponent, type: uploadType, date: Date())
        vm.uploadedMaterials.append(material)
        selection(for: uploadType).wrappedValue = material.id
    }

    /// Removes the file from the uploaded materials so it no longer shows up for any job.
    private func delete(_ material: Material) {
        vm.uploadedMaterials.removeAll { $0.id == material.id }
        
        if selectedResumeID == material.id { selectedResumeID = nil }
        if selectedCoverLetterID == material.id { selectedCoverLetterID = nil }
    }
    
    private func save() {
        let all = vm.uploadedMaterials
        materials = [selectedResumeID, selectedCoverLetterID]
            .compactMap { id in all.first(where: { $0.id == id }) }
        dismiss()
    }

    // MARK: - Rows
    @ViewBuilder
    private func materialRow(_ material: Material, selection: Binding<UUID?>) -> some View {
        let isSelected = selection.wrappedValue == material.id

        HStack(spacing: 12) {
            ZStack {
                if isSelected {
                    Circle().fill(.primary)
                    Circle().fill(.background).frame(width: 8, height: 8)
                } else {
                    Circle().strokeBorder(.tertiary, lineWidth: 1.5)
                }
            }
            .frame(width: 28, height: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text(material.title)
                    .fontWeight(.semibold)
                    .lineLimit(1)

                Text("Uploaded \(material.uploadedDate)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
        .contentShape(Rectangle())
        .onTapGesture {
            // tapping the selected file again clears the selection
            selection.wrappedValue = isSelected ? nil : material.id
        }
    }

    /// A titled box listing the uploaded files of one type, plus an upload row.
    @ViewBuilder
    private func materialSection(title: String, type: MaterialType, uploadText: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)

            VStack(spacing: 0) {
                ForEach(options(for: type)) { material in
                    SwipeToDelete {
                        withAnimation {
                            delete(material)
                        }
                    } content: {
                        materialRow(material, selection: selection(for: type))
                    }
                    Divider()
                }

                Button {
                    uploadType = type
                    showFileImporter = true
                } label: {
                    Text(uploadText)
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)
                        .padding(.vertical, 16)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(.gray.opacity(0.3), lineWidth: 1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    var body: some View {
        VStack(spacing: 20){

            // title and close button
            HStack{
                Text("Materials")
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

            Text("Save the exact versions you sent so you can prep from the right one.")
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)

            // only the lists scroll, so the title and Save stay on screen
            ScrollView {
                VStack(spacing: 20) {
                    materialSection(title: "Resume", type: .resume, uploadText: "Upload new resume")
                    materialSection(title: "Cover letter", type: .coverLetter, uploadText: "Upload new cover letter")
                }
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)

            Spacer()

            CButton(text: "Save", buttonType: .black, fullWidth: true) {
                save()
            }

        }
        .frame(maxHeight: .infinity, alignment: .top)
        .padding()
        .fileImporter(isPresented: $showFileImporter, allowedContentTypes: [.pdf]) { result in
            handleImport(result)
        }
    }
}

/// Wraps a row so swiping it to the left reveals a red Delete button.
struct SwipeToDelete<Content: View>: View {
    let onDelete: () -> Void
    @ViewBuilder let content: Content
    
    private let buttonWidth: CGFloat = 80
    
    @State private var offset: CGFloat = 0
    @State private var isOpen = false
    
    var body: some View {
        ZStack(alignment: .trailing) {
            Button(role: .destructive) {
                onDelete()
            } label: {
                Text("Delete")
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .frame(width: buttonWidth)
                    .frame(maxHeight: .infinity)
                    .background(Color.red)
            }
            
            content
                .background(Color(.systemBackground))
                .offset(x: offset)
                // simultaneous so vertical scrolling in the list still works
                .simultaneousGesture(
                    DragGesture(minimumDistance: 15)
                        .onChanged { value in
                            guard abs(value.translation.width) > abs(value.translation.height) else { return }
                            let start: CGFloat = isOpen ? -buttonWidth : 0
                            offset = min(0, max(-buttonWidth, start + value.translation.width))
                        }
                        .onEnded { _ in
                            withAnimation(.easeOut(duration: 0.2)) {
                                isOpen = offset < -buttonWidth / 2
                                offset = isOpen ? -buttonWidth : 0
                            }
                        }
                )
        }
        .clipped()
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
//    MatieralsModal(materials: .constant([.init(title: "Resume", type: .resume, date: Date())]))
//    ReminderModal()
}
