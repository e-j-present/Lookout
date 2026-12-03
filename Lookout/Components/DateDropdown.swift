//
//  DateDropdown.swift
//  Lookout
//

import SwiftUI

/// Creates a dropdown menu that when clicked displays the iOS calendar picker. The text displayed is the month and year selected
struct DateDropdown: View {
    
    @Binding var date: Date
    
    /// title displayed above the box
    var title: String = "Graduation"
    
    @State private var showingDatePicker = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            
            Text(title)
                .font(.system(size: 18))
                .bold()
            
            Button {
                showingDatePicker = true
            } label: {
                // gets the date on one side and the down arrow on the other
                HStack {
                    Text(date.formatted(.dateTime.month(.wide).year()))
                        .font(.system(size: 22))
                        .foregroundStyle(.primary)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.down")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(.gray)
                }
                .padding(.horizontal, 32)
                .frame(height: 60)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(Color.white)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 2)
                )
            }
            .buttonStyle(.plain)
        }
        /// the iOS calendar that is showed when clicked
        .sheet(isPresented: $showingDatePicker) {
            VStack {
                DatePicker(
                    "Graduation Date",
                    selection: $date,
                    displayedComponents: [.date]
                )
                .datePickerStyle(.graphical)
                .padding()
                
                Button("Done") {
                    showingDatePicker = false
                }
                .font(.headline)
                .padding(.bottom)
            }
            .presentationDetents([.medium])
        }
    }
}

/// Same look as `DateDropdown`, but the date is optional. Shows `placeholder` until a date is chosen.
/// The picker sheet has a "Clear" button to go back to no date.
struct OptionalDateDropdown: View {

    @Binding var date: Date?

    /// title displayed above the box
    var title: String
    /// text shown in the box while there is no date
    var placeholder: String = "Optional: Application deadline date"

    @State private var showingDatePicker = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            Text(title)
                .font(.system(size: 18))
                .bold()

            Button {
                if date == nil { date = Date() }
                showingDatePicker = true
            } label: {
                HStack {
                    Text(date?.formatted(.dateTime.month(.abbreviated).day().year()) ?? placeholder)
                        .font(.system(size: date == nil ? 18 : 22))
                        .foregroundStyle(date == nil ? .secondary : .primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)

                    Spacer()

                    Image(systemName: "chevron.down")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(.gray)
                }
                .padding(.horizontal, 32)
                .frame(height: 60)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(Color.white)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 2)
                )
            }
            .buttonStyle(.plain)
        }
        .sheet(isPresented: $showingDatePicker) {
            VStack {
                DatePicker(
                    title,
                    selection: Binding(
                        get: { date ?? Date() },
                        set: { date = $0 }),
                    displayedComponents: [.date]
                )
                .datePickerStyle(.graphical)
                .padding()

//                Button("Done") {
//                    showingDatePicker = false
//                }
//                .font(.headline)

                Button("Clear", role: .destructive) {
                    date = nil
                    showingDatePicker = false
                }
                .padding(.bottom)
            }
            .presentationDetents([.medium])
        }
    }
}

#Preview {
    DateDropdown(
        date: .constant(
            Calendar.current.date(
                from: DateComponents(year: 2027, month: 5)
            )!
        ),
        title: "Graduation"
    )
    .padding()
}
