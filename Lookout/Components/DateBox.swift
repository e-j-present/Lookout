//
//  DateBox.swift
//  Lookout
//
import SwiftUI

/// A tappable box that shows the current value of a date.
/// Attach a `.popover` to it to let the user pick the date.
struct DateBox: View {
    let text: String
    /// shows the text in a muted color, for empty values like "Add deadline"
    var isPlaceholder: Bool = false
    var isEnabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(text)
                .foregroundStyle(isPlaceholder || !isEnabled ? .secondary : .primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(.tertiary, lineWidth: 1)
                }
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
    }
}

#Preview {
    VStack {
        DateBox(text: "Oct 15") {}
        DateBox(text: "Add deadline", isPlaceholder: true) {}
        DateBox(text: "Not applied yet", isEnabled: false) {}
    }
    .padding()
}
