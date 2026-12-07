//
//  MaterialRow.swift
//  Lookout
//
import SwiftUI

/// One uploaded file in a material list: a selection circle, the file name and the upload date.
/// Tapping it selects it, and tapping the selected row again clears the selection.
struct MaterialRow: View {
    let material: Material
    @Binding var selection: UUID?

    private var isSelected: Bool {
        selection == material.id
    }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                if isSelected {
                    Circle().fill(Color.lookoutAccent)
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
            selection = isSelected ? nil : material.id
        }
    }
}

#Preview {
    @Previewable @State var selection: UUID? = nil
    let material = Material(title: "My_Resume.pdf", type: .resume, date: Date())
    return MaterialRow(material: material, selection: $selection)
}
