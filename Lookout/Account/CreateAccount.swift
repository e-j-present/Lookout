import SwiftUI

// Used when signing up for account to get password strength
enum PasswordStrength: Int {
    case weak = 1
    case medium = 2
    case strong = 3
    case excellent = 4

    var label: String {
        switch self {
        case .weak:
            return "Weak"
        case .medium:
            return "Medium"
        case .strong:
            return "Strong"
        case .excellent:
            return "Excellent"
        }
    }

    var color: Color {
        switch self {
        case .weak:
            return .red
        case .medium:
            return .yellow
        case .strong:
            return .green.opacity(0.5)
        case .excellent:
            return .green
        }
    }
}

struct CreateAccount: View {
    private let vm = ViewModel.shared

    @State private var firstName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var showErrorMessage = false
    @State private var errorTitle = "Couldn't Connect"
    @State private var errorMessage = "Check your connection and try again. Your info is still here."

    private let passwordOriginalHintMessage = "Use 8+ characters with a number or symbol"
    @State private var passwordHintMessage = "Use 8+ characters with a number or symbol"
    @State private var passwordShowErrorMessage = false

    private var passwordStrength: PasswordStrength {
        switch password.count {
        case 0...4:
            return .weak
        case 5...7:
            return .medium
        case 8...11:
            return .strong
        default:
            return .excellent
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Account details and validation feedback
            VStack(alignment: .leading) {
                Text("Create your account")
                    .font(.title)
                    .fontWeight(.semibold)

                Text("Track every application and get a heads-up before anything's due.")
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
                label: "First Name",
                placeholder: "First name",
                text: $firstName,
                inputType: .firstName
            )

            CTextField(
                label: "Email",
                placeholder: "you@school.edu",
                text: $email,
                inputType: .email
            )

            CTextField(
                label: "Password",
                placeholder: "Create a password",
                text: $password,
                inputType: .password,
                hint: passwordHintMessage,
                showErrorMessage: passwordShowErrorMessage
            )
            
            // displays the strength bar
            if !password.isEmpty {
                HStack {
                    ForEach(1..<5) { index in
                        Capsule()
                            .foregroundStyle(
                                index <= passwordStrength.rawValue
                                    ? AnyShapeStyle(AccentTheme.shared.accentColor)
                                    : AnyShapeStyle(.secondary)
                            )
                            .frame(height: 5)
                    }

                    Text(passwordStrength.label)
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                        .foregroundStyle(passwordStrength.color)
                }
                .fixedSize(horizontal: false, vertical: true)
            }

            CButton(text: "Create account", buttonType: .black, fullWidth: true) {
                vm.createAccount(
                    firstName: firstName,
                    email: email,
                    password: password,
                    passwordStrength: passwordStrength
                ) { code in
                    if case .emptyAccountInfo(let emptyAccountInfo) = code {
                        withAnimation {
                            switch emptyAccountInfo {
                            case .name:
                                errorTitle = "Empty name"
                                errorMessage = "You must provide a name."
                                showErrorMessage = true
                            case .email:
                                errorTitle = "Empty email"
                                errorMessage = "You must provide an email address."
                                showErrorMessage = true
                            case .password:
                                errorTitle = "Empty password"
                                errorMessage = "You must provide a password."
                                showErrorMessage = true
                            default:
                                showErrorMessage = false
                            }
                        }
                    }

                    if case .passwordInfo(let passwordInfo) = code {
                        withAnimation {
                            switch passwordInfo {
                            case .weak:
                                passwordHintMessage = "Too weak."
                                passwordShowErrorMessage = true
                            default:
                                passwordHintMessage = passwordOriginalHintMessage
                                passwordShowErrorMessage = false
                            }
                        }
                    }
                }

                if !showErrorMessage && !passwordShowErrorMessage {
                    vm.setRoot(.roles)
                }
            }

            Text("By continuing you agree to our Terms and Privacy policy.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity)

            Spacer()

            HStack(spacing: 5) {
                Spacer()

                Text("Already have an account?")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Button("Log in") {
                    vm.replaceTop(with: .logIn)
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
    CreateAccount()
}
