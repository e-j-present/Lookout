//
//  ReminderModal.swift
//  Lookout
//
//  Created by Ethan Present on 12/2/26.
//

import SwiftUI

struct ReminderModal: View {
    @Environment(\.dismiss) private var dismiss
    
    /// the job the reminder belongs to
    let jobID: UUID
    /// the reminder being edited. nil when creating a new one
    let existing: Reminder?
    
    let vm = ViewModel.shared
    
    private let presets = ["Take online assessment", "Prepare for interview", "Follow up", "Application deadline"]
    
    @State private var title: String
    @State private var date: Date
    @State private var time: Date
    @State private var notify: ReminderNotifyOption
    
    @State private var showDatePicker = false
    @State private var showTimePicker = false
    @State private var showDeleteConfirmation = false
    
    /// Pass `reminder` to edit (or delete) an existing reminder, leave it out to create a new one.
    init(jobID: UUID, reminder: Reminder? = nil) {
        self.jobID = jobID
        self.existing = reminder
        _title = State(initialValue: reminder?.title ?? "")
        _date = State(initialValue: reminder?.date ?? Date())
        _time = State(initialValue: reminder?.date ?? Date())
        _notify = State(initialValue: reminder?.notify ?? .dayBefore)
    }
    
    private var trimmedTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    /// the chosen date combined with the chosen time of day
    private var dueDate: Date {
        let calendar = Calendar.current
        let parts = calendar.dateComponents([.hour, .minute], from: time)
        return calendar.date(bySettingHour: parts.hour ?? 0, minute: parts.minute ?? 0, second: 0, of: date) ?? date
    }
    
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
                Text(existing == nil ? "New reminder" : "Edit reminder")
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
                    ForEach(ReminderNotifyOption.allCases, id: \.self){ option in
                        Chip(text: option.label, chipType: notify == option ? .black : .white){
                            notify = option
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Spacer()

            VStack(spacing: 12) {
                CButton(text: existing == nil ? "Save reminder" : "Save changes", buttonType: .black, fullWidth: true) {
                    if let existing {
                        vm.updateReminder(jobID: jobID, reminderID: existing.id, title: trimmedTitle, date: dueDate, notify: notify)
                    } else {
                        vm.addReminder(jobID: jobID, title: trimmedTitle, date: dueDate, notify: notify)
                    }
                    dismiss()
                }
                .disabled(trimmedTitle.isEmpty)
                .opacity(trimmedTitle.isEmpty ? 0.5 : 1)
                
                if let existing {
                    CButton(text: "Delete reminder", buttonType: .destructive, fullWidth: true) {
                        showDeleteConfirmation = true
                    }
                    .alert("Delete this reminder?", isPresented: $showDeleteConfirmation) {
                        Button("Delete reminder", role: .destructive) {
                            vm.deleteReminder(jobID: jobID, reminderID: existing.id)
                            dismiss()
                        }
                        Button("Cancel", role: .cancel) {}
                    } message: {
                        Text("This can't be undone.")
                    }
                }
            }

        }
        .frame(maxHeight: .infinity, alignment: .top)
        .padding()
    }
}

#Preview {
    ReminderModal(jobID: UUID())
}
