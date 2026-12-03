//
//  NewNoteModal.swift
//  Lookout
//
//  Created by Ethan Present on 12/2/26.
//

import SwiftUI

struct NewNoteModal: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var notes: [NoteItem]
    /// Number of interviews the job currently has. The round dropdown offers 1 through this number plus one.
    let interviewRounds: Int
    
    @State var selectedType: NoteType = .recruiter
    @State var noteText: String = ""
    @State private var selectedRound: String?
    
    init(notes: Binding<[NoteItem]>, interviewRounds: Int, currentRound: Int = 1) {
        _notes = notes
        self.interviewRounds = interviewRounds
        _selectedRound = State(initialValue: "Interview \(min(max(currentRound, 1), interviewRounds + 1))")
    }
    
    /// "Interview 1" ... "Interview N+1", where N is how many interviews the job has
    private var roundOptions: [String] {
        (1...(interviewRounds + 1)).map { "Interview \($0)" }
    }
    
    var body: some View {
        VStack(spacing: 20){
            
            // title and close button
            HStack{
                Text("New Note")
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
            
            
            
            //type
            VStack(alignment: .leading){
                Text("Type")
                
                FlowLayout{
                    ForEach(NoteType.allCases, id: \.self){ type in
                        Chip(text: type.label, chipType: selectedType.label == type.label ? .black : .white){
                            selectedType = type
                        }
                    }
                }
            }
            
            // round drop down
            if selectedType == .interviewRound{
                VStack(alignment: .leading){
                    Text("Round")
                    
                    CDropDown(
                        options: roundOptions,
                        selection: $selectedRound,
                        placeholder: "Select a round")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .zIndex(1)
            }
            
            // note
            VStack(alignment: .leading){
                Text("Note")
                
                TextField("TextField", text: $noteText, axis: .vertical)
                    .frame(minHeight: 150, alignment: .top)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(.white)
                            .stroke(.primary, lineWidth: 2)
                    )
                    .lineLimit(1...10)
                
            }
            
            Spacer()
            
            CButton(text: "Save note", buttonType: .black, fullWidth: true) {
                notes.append(NoteItem(
                    // interview notes are tagged with the round, e.g. "Interview 2"
                    tag: selectedType == .interviewRound ? (selectedRound ?? selectedType.label) : selectedType.label,
                    date: "Today",
                    notes: noteText))
                dismiss()
            }
            
            
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .padding()
    }
}
#Preview {
    NewNoteModal(notes: .constant([]), interviewRounds: 2)
}
