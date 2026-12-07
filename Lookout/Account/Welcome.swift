import SwiftUI

struct Welcome: View {
    private let vm = ViewModel.shared

    var body: some View {
        VStack(spacing: 8) {
            Spacer()
            
            // Logo
            Image("Lookout_logo")
                .foregroundStyle(.white)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(AccentTheme.shared.accentColor)
                )

            Text("Lookout")
                .font(.title)
                .fontWeight(.semibold)

            Text("Every application, one place.\nNever miss a next step.")
                .font(.title3)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Spacer()

            // Start account creation from the primary call to action
            CButton(
                text: "Get started",
                buttonType: .black,
                fullWidth: true,
                cornerRadius: 8
            ) {
                vm.push(.createAccount)
            }

            HStack(spacing: 5) {
                Text("Already have an account?")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Button("Log in") {
                    vm.push(.logIn)
                }
                .foregroundStyle(AccentTheme.shared.accentColor)
                .font(.subheadline)
                .fontWeight(.semibold)
            }
        }
        .padding(.horizontal)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    Welcome()
}
