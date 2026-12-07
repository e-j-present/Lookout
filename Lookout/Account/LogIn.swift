import SwiftUI

struct LogIn: View {
    private let vm = ViewModel.shared

    @State private var email = ""
    @State private var password = ""
    @State private var showErrorMessage = false
    @State private var errorTitle = "Couldn't Connect"
    @State private var errorMessage = "Check your connection and try again. Your info is still here."

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Introductory copy keeps the purpose of the screen clear
            VStack(alignment: .leading) {
                Text("Welcome back")
                    .font(.title)
                    .fontWeight(.semibold)

                Text("Log in to pick up where you left off")
                    .foregroundStyle(.secondary)
            }

            if showErrorMessage {
                VStack(alignment: .leading) {
                    Text(errorTitle)
                        .foregroundStyle(.red)
                        .fontWeight(.semibold)

                    Text(errorMessage)
                        .foregroundStyle(.secondary)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.quinary)
                )
            }

            CTextField(
                label: "Email",
                placeholder: "you@school.edu",
                text: $email,
                inputType: .email
            )

            CTextField(
                label: "Password",
                placeholder: "Enter password",
                text: $password,
                inputType: .password
            )

            HStack {
                Spacer()

                Button("Forgot Password") {
                    // Password recovery is not implemented
                }
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(AccentTheme.shared.accentColor)
            }

            CButton(text: "Log in", buttonType: .black, fullWidth: true) {
                let loginSucceeded = vm.login(email: email, password: password)

                if loginSucceeded {
                    withAnimation {
                        showErrorMessage = false
                    }
                    vm.setRoot(.mainNavScreen)
                } else {
                    withAnimation {
                        errorTitle = "Incorrect email or password"
                        errorMessage = "The email or password you provided was incorrect. Try again."
                        showErrorMessage = true
                    }
                }
            }

            Spacer()

            HStack(spacing: 5) {
                Spacer()

                Text("New to Lookout?")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Button("Create an Account") {
                    vm.replaceTop(with: .createAccount)
                }
                .foregroundStyle(AccentTheme.shared.accentColor)
                .font(.subheadline)
                .fontWeight(.semibold)

                Spacer()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding()
    }
}

#Preview {
    LogIn()
}
