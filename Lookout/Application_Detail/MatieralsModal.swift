//
//  MatieralsModal.swift
//  Lookout
//
//  Created by Ethan Present on 12/2/26.
//
import SwiftUI
import UniformTypeIdentifiers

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



#Preview{
    MatieralsModal(materials: .constant([.init(title: "Resume", type: .resume, date: Date())]))
}
