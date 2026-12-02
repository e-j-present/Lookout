//
//  EditApplication.swift
//  Lookout
//
//  Created by Ethan Present on 12/2/26.
//

import SwiftUI

struct EditApplication: View {
    
    @State private var companyText: String = ""
    @State private var roleText: String = ""
    @State private var linkText: String = ""
    
    
    var body: some View {
        VStack(spacing: 20){
            
            CTextField(label: "Company", placeholder: "", text: $companyText, inputType: .genericText)
            
            CTextField(label: "Role", placeholder: "", text: $roleText, inputType: .genericText)
            
            CTextField(label: "Link Text", placeholder: "", text: $linkText, inputType: .url)
            
            
        }
        .navigationBarBackButtonHidden(true)
        .navigationTitle("Edit application")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button{
                    
                } label: {
                    Text("Cancel")
                }
            }
            
            ToolbarItem(placement: .topBarTrailing) {
                Button{
                    
                } label: {
                    Text("Save")
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .padding()
    }
}

#Preview {
    EditApplication()
}
