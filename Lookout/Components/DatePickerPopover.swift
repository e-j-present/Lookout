//
//  DatePickerPopover.swift
//  Lookout
//
import SwiftUI

/// The content of a date popover: a graphical date picker, with an optional time and an optional remove button.
/// Use it inside `.popover(isPresented:)`, usually on a `DateBox`.
struct DatePickerPopover: View {
    @Binding var selection: Date
    /// the dates that can be picked (anything by default)
    var range: ClosedRange<Date> = Date.distantPast...Date.distantFuture
    /// also pick a time of day
    var includesTime: Bool = false
    /// shows a destructive button under the picker, for dates that are optional
    var removeTitle: String = "Remove date"
    var onRemove: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 8) {
            DatePicker(
                "",
                selection: $selection,
                in: range,
                displayedComponents: includesTime ? [.date, .hourAndMinute] : [.date])
            .datePickerStyle(.graphical)
            .labelsHidden()

            if let onRemove {
                Button(removeTitle, role: .destructive, action: onRemove)
            }
        }
        .padding()
        .frame(width: 340)
        .presentationCompactAdaptation(.popover)
    }
}

#Preview {
    @Previewable @State var date = Date()
    return DatePickerPopover(selection: $date, includesTime: true, onRemove: {})
}
