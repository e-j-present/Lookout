//
//  UpdateStageModal.swift
//  Lookout
//
import SwiftUI
struct UpdateStageModal: View {
    @Environment(\.dismiss) private var dismiss

    @Binding var job: Job

    let vm = ViewModel.shared

    // the "Add a reminder for this stage" toggle
    @State var addReminder: Bool = false

    // Draft values (selected row, interview rounds and stage dates). Nothing is written to the job
    // until Save is tapped, so closing with the X or swiping the sheet away discards them.
    @State private var draft: StageDraft
    // the stage whose date picker is currently open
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

        let draft = StageDraft(
            createdAt: current.createdAt,
            stageDates: current.stageDates,
            rounds: rounds,
            selectedStep: selected)
        _draft = State(initialValue: draft)

        // the toggle starts on when the current stage already has a reminder
        if let key = draft.stageKey(for: selected), key.isScheduled {
            _addReminder = State(initialValue: model.hasStageReminder(jobID: current.id, key: key))
        }
    }
    
    // The toggle shows whether the newly selected stage already has a reminder.
    private func syncReminderToggle() {
        if let key = draft.stageKey(for: draft.selectedStep), key.isScheduled {
            addReminder = vm.hasStageReminder(jobID: job.id, key: key)
        } else {
            addReminder = false
        }
    }

    private func select(_ index: Int) {
        draft.select(index)
        syncReminderToggle()
    }

    private func addRound() {
        draft.addRound()
        syncReminderToggle()
    }

    private func removeLastRound() {
        if draft.removeLastRound() {
            syncReminderToggle()
        }
    }

    private func save() {
        if draft.selectedStep == draft.closedIndex && job.status != .closed {
            showCloseConfirmation = true
        } else {
            commit()
        }
    }

    private func commit() {
        vm.setStage(jobID: job.id, stepIndex: draft.selectedStep, rounds: draft.roundCount, dates: draft.dates)

        // the reminder uses the stage's date and time, and follows it if the date changes later
        if let key = draft.reminderKey {
            if addReminder {
                vm.setStageReminder(jobID: job.id, key: key)
            } else {
                vm.removeStageReminder(jobID: job.id, key: key)
            }
        }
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

    private func datePicker(for key: StageKey) -> some View {
        DatePickerPopover(
            selection: Binding(
                get: { draft.dates[key] ?? Date() },
                set: { draft.setDate(key, $0) }),
            // dates for things that already happened can't be in the future
            range: Date.distantPast...(key.isScheduled ? Date.distantFuture : Date()),
            includesTime: key.isScheduled,
            // online assessment and interview dates are optional
            onRemove: key.isScheduled ? {
                draft.dates[key] = nil
                editingKey = nil
            } : nil)
    }

    // The tappable date (or "Add date") shown on the right of a row.
    @ViewBuilder
    private func dateButton(for key: StageKey, subtitle: String?) -> some View {
        if let date = draft.dates[key] {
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
                draft.setDate(key, Date())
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
        let isSelected = draft.selectedStep == index
        let completed = draft.isCompleted(index)

        HStack(spacing: 12) {
            ZStack {
                if isSelected {
                    Circle().fill(Color.lookoutAccent)
                    Circle().fill(.background).frame(width: 8, height: 8)
                } else if completed {
                    Circle().fill(.quinary)
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Color.lookoutAccent)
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

            if let key = draft.stageKey(for: index), key != .closed {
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
        let steps = vm.timelineSteps(rounds: draft.roundCount)

        return VStack(spacing: 0) {
            // Saved ... last interview
            ForEach(0...draft.lastInterviewIndex, id: \.self) { index in
                stageRow(
                    index: index,
                    title: steps[index].title,
                    showsRemove: draft.roundCount > 1 && index == draft.lastInterviewIndex)
                Divider()
            }

            // add interview
            HStack(spacing: 12) {
                Image(systemName: "plus")
                    .font(.system(size: 12, weight: .semibold))
                    .frame(width: 28, height: 28)
                    .background(Circle().fill(.quinary))
                Text("Add Interview \(draft.roundCount + 1)")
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

            stageRow(index: draft.offerIndex, title: "Offer")
            Divider()
            stageRow(index: draft.closedIndex, title: "Closed", subtitle: "Rejected, withdrew, or not interested")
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

            VStack(alignment: .leading, spacing: 6) {
                Toggle(isOn: Binding(
                    get: { draft.reminderKey != nil && addReminder },
                    set: { addReminder = $0 })) {
                    Text("Add a reminder for this stage")
                }
                .tint(Color.lookoutAccent)
                .disabled(draft.reminderKey == nil)

                if let reminderCaption = draft.reminderCaption {
                    Text(reminderCaption)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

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


#Preview {
    UpdateStageModal(job: .constant(Job(role: "Software", company: "Google", source: .handshake, status: .applied)))
}
