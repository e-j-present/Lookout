//
//  SheetView.swift
//  Lookout
//

import SwiftUI

struct SheetView: View{
    @Environment(\.dismiss) private var dismiss
    var vm = ViewModel.shared
    
    @State var text: String = ""
    
    var body: some View{
        VStack{
            HStack{
                Text("Add application")
                    .font(.title)
                    .fontWeight(.bold)
                Spacer()
                
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .foregroundStyle(AccentTheme.shared.accentColor)
                }
            }
            .padding(.vertical)
            
            Text("Paste a link from LinkedIn, Indeed, or Handshake.")
                .fontWeight(.light)
                .foregroundStyle(.gray)
                .padding(.vertical)
            CTextField(label: "Job link", placeholder: "Paste a job link", text: $text, inputType: .url)
            
            HStack {
                VStack {
                    Text("Link on your clipboard                    ")
                        .fontWeight(.light)
                        .foregroundStyle(.gray)
                    Text("indeed.com/viewjob?jk=8f2a91c")
                }
                Spacer()
                CButton(text: "Use", buttonType: .black){
                    text = "indeed.com/viewjob?jk=8f2a91c"
                }
            }
            .padding(.vertical)
            
            Text("-------------------- or --------------------")
                .padding()
            
            CButton(text: "Enter details by hand", buttonType: .white, fullWidth: true) {
                dismiss()
                vm.push(.addScreen(roleText: "", companyText: "", sourceText: "", selectedStage: .saved))
            }
            CButton(text: "Continue", buttonType: .black, fullWidth: true) {
                if text != "" {
                    dismiss()
                    if text == "indeed.com/viewjob?jk=8f2a91c" {
                        vm.push(.addScreen(roleText: "Product Analyst", companyText: "Dell Technologies", sourceText: "Indeed", selectedStage: .applied))
                    } else {
                        vm.push(.addScreen(roleText: "error", companyText: "", sourceText: "", selectedStage: .applied))
                    }
                }
            }
            .opacity(text == "" ? 0.25 : 1.0)
            Spacer()
        }
        .padding()
    }
}
