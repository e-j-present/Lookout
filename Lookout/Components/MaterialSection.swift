//
//  MaterialSection.swift
//  Lookout
//
import SwiftUI

/// A titled box listing the uploaded files of one type, plus an upload row.
/// Rows can be swiped to delete. The screen decides what delete and upload actually do.
struct MaterialSection: View {
    let title: String
    /// the uploaded files to list (already filtered to one type)
    let materials: [Material]
    /// the id of the selected file
    @Binding var selection: UUID?
    let uploadText: String

    var onDelete: (Material) -> Void
    var onUpload: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)

            VStack(spacing: 0) {
                ForEach(materials) { material in
                    SwipeToDelete {
                        withAnimation {
                            onDelete(material)
                        }
                    } content: {
                        MaterialRow(material: material, selection: $selection)
                    }
                    Divider()
                }

                Button {
                    onUpload()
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
}

#Preview {
    @Previewable @State var selection: UUID? = nil
    return MaterialSection(
        title: "Resume",
        materials: [Material(title: "My_Resume.pdf", type: .resume, date: Date())],
        selection: $selection,
        uploadText: "Upload new resume",
        onDelete: { _ in },
        onUpload: {})
    .padding()
}
