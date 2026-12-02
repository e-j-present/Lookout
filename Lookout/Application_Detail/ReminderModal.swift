//
//  ReminderModal.swift
//  Lookout
//
//  Created by Ethan Present on 12/2/26.
//

import SwiftUI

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

#Preview {
    ReminderModal()
}
