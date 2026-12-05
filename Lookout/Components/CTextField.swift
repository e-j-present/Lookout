//
//  CTextField.swift
//  Lookout
//
import SwiftUI

/// Main text field used throughout the app
struct CTextField: View {
    /// Text displayed above the text field
    var label: String
    var placeholder: String
    /// value of the text field
    @Binding var text: String
    /// type of the input. Look at `CTextFieldInputType`
    let inputType: CTextFieldInputType
    /// text displayed below the ltext field
    var hint: String? = nil
    /// true to turn the hint message red, false to keep it gray
    var showErrorMessage: Bool = false
    
    var body: some View {
        VStack(alignment: .leading) {
            Text(label)
            ZStack {
                TextField(text: $text) {
                    Text(placeholder)
                }
                .opacity(inputType == .password ? 0.0 : 1.0)
                
                SecureField(text: $text) {
                    Text(placeholder)
                }
                .opacity(inputType == .password ? 1.0 : 0.0)
            }
            .padding()
            .overlay{
                RoundedRectangle(cornerRadius: 8)
                    .stroke(.tertiary, lineWidth: 1)
            }
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            .keyboardType(inputType.keyboardType)
            .textContentType(inputType.textContentType)
            if let hint {
                Text(hint)
                    .foregroundColor(showErrorMessage ? .red : .secondary)
            }
        }
    }
}

#Preview {
    @Previewable @State var text: String = ""
    CTextField(label: "First name", placeholder: "First name", text: $text, inputType: .password, hint: "Enter your first name", showErrorMessage: false)
        .padding(.horizontal)
}
