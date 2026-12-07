//
//  MaterialsModal.swift
//  Lookout
//
//
import SwiftUI
import UniformTypeIdentifiers

struct MaterialsModal: View {
    @Environment(\.dismiss) private var dismiss

    // the materials attached to the job (at most one resume and one cover letter)
    @Binding var materials: [Material]

    let vm = ViewModel.shared

    // Draft selection. Nothing is written to the job until Save is tapped.
    @State private var selectedResumeID: UUID?
    @State private var selectedCoverLetterID: UUID?

    // which "Upload new ..." button opened the file picker
    @State private var uploadType: MaterialType = .resume
    @State private var showFileImporter = false

    init(materials: Binding<[Material]>) {
        _materials = materials

        let attached = materials.wrappedValue
        _selectedResumeID = State(initialValue: attached.first(where: { $0.type == .resume })?.id)
        _selectedCoverLetterID = State(initialValue: attached.first(where: { $0.type == .coverLetter })?.id)
    }
    // MARK: - Helpers
    // every uploaded file of the given type
    private func options(for type: MaterialType) -> [Material] {
        vm.uploadedMaterials.filter { $0.type == type }
    }

    private func selection(for type: MaterialType) -> Binding<UUID?> {
        type == .resume ? $selectedResumeID : $selectedCoverLetterID
    }

    // Adds the picked file to the uploaded materials and selects it.
    private func handleImport(_ result: Result<URL, Error>) {
        guard case .success(let url) = result else { return }

        let material = Material(title: url.lastPathComponent, type: uploadType, date: Date())
        vm.uploadedMaterials.append(material)
        selection(for: uploadType).wrappedValue = material.id
    }

    // Removes the file from the uploaded materials so it no longer shows up for any job.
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

    // MARK: - Sections
    private func section(title: String, type: MaterialType, uploadText: String) -> some View {
        MaterialSection(
            title: title,
            materials: options(for: type),
            selection: selection(for: type),
            uploadText: uploadText,
            onDelete: { delete($0) },
            onUpload: {
                uploadType = type
                showFileImporter = true
            })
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
                    section(title: "Resume", type: .resume, uploadText: "Upload new resume")
                    section(title: "Cover letter", type: .coverLetter, uploadText: "Upload new cover letter")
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
    MaterialsModal(materials: .constant([.init(title: "Resume", type: .resume, date: Date())]))
}
