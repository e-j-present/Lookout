//
//  FirstApplication.swift
//  Lookout
//
import SwiftUI

struct FirstApplication: View {

    var vm = ViewModel.shared

    @State private var text = ""

    var body: some View {
        VStack {
            // Show progress through the onboarding flow
            PageBar(currentPage: 4, totalPages: 4, showBack: true) {
                vm.pop()
            }
                .padding()
            Text("Add your first application")
                .font(.system(size: 32))
                .bold()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
            Text("Paste a job link and we'll pull the company, role, and source.")
                .font(.callout)
                .foregroundStyle(.gray)
            CTextField(label: "Job link", placeholder: "", text: $text, inputType: .url, hint: "Works with LinkedIn, Indeed, and Handshake links.")
                .padding()
            Text("------------------ or ------------------")
                .font(.callout)
                .foregroundStyle(.gray)
            CButton(text: "Enter details by hand", buttonType: .white, fullWidth: true, cornerRadius: 8){}
                .padding(.horizontal)
            Spacer()
            CButton(text: "Continue", buttonType: .black, fullWidth: true, cornerRadius: 8){
                vm.push(.submitFirst)
            }
                .padding()
        }
        .navigationBarBackButtonHidden(true)
    }
}

#Preview {
    FirstApplication()
}
