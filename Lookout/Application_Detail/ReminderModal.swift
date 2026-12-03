//
//  ReminderModal.swift
//  Lookout
//
//  Created by Ethan Present on 12/2/26.
//

import SwiftUI

struct ReminderModal: View {
    @Environment(\.dismiss) private var dismiss
    
    /// the job the new reminder is added to
    let jobID: UUID
    
    let vm = ViewModel.shared
    
    private let presets = ["Take online assessment", "Prepare for interview", "Follow up", "Application deadline"]
    
    @State private var title: String = ""
    @State private var date = Date()
    @State private var time = Date()
    @State private var notify: ReminderNotifyOption = .dayBefore
    
    @State private var showDatePicker = false
    @State private var showTimePicker = false
    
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
                    ForEach(ReminderNotifyOption.allCases, id: \.self){ option in
                        Chip(text: option.label, chipType: notify == option ? .black : .white){
                            notify = option
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Spacer()

            CButton(text: "Save reminder", buttonType: .black, fullWidth: true) {
                vm.addReminder(jobID: jobID, title: trimmedTitle, date: dueDate, notify: notify)
                dismiss()
            }
            .disabled(trimmedTitle.isEmpty)
            .opacity(trimmedTitle.isEmpty ? 0.5 : 1)

        }
        .frame(maxHeight: .infinity, alignment: .top)
        .padding()
    }
}

#Preview {
    ReminderModal(jobID: UUID())
}
