import SwiftUI

struct SubmitFirst: View {

    var vm = ViewModel.shared

    @State private var company: String = "Google"
    @State private var role: String = "Associate Product Manager"
    @State private var source: String = "LinkedIn"

    @State private var isSaved: Bool = false
    @State private var isApplied: Bool = false

    @State private var isLoading: Bool = true

    var body: some View {
        // Show a loading state while the posting details are gathered
        Group {
            if isLoading {
                GatheringInfoView {
                    vm.pop()
                }
                .transition(.opacity)
            } else {
                applicationForm
                    .transition(.opacity)
            }
        }
        .navigationBarBackButtonHidden(true)
        .onAppear {
            // Simulate reading and extracting the LinkedIn posting.
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                withAnimation(.easeInOut(duration: 0.35)) {
                    isLoading = false
                }
            }
        }
    }

    private var applicationForm: some View {
        VStack(spacing: 1) {
            PageBar(currentPage: 4, totalPages: 4, showBack: true) {
                vm.pop()
            }
            .padding()

            Text("Look right?")
                .font(.system(size: 40))
                .bold()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)

            Text("Fix anything we got wrong before saving.")
                .font(.callout)
                .foregroundStyle(.gray)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()

            VStack(spacing: 5) {
                Text("")

                Text("Found it on LinkedIn")
                    .bold()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)

                Text("We filled in the details below.")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)

                Text("")
            }
            .background(Color(.systemGray5))
            .cornerRadius(12)
            .padding(.horizontal)

            CTextField(
                label: "Company",
                placeholder: "",
                text: $company,
                inputType: .genericText
            )
            .padding()

            CTextField(
                label: "Role",
                placeholder: "",
                text: $role,
                inputType: .genericText
            )
            .padding()

            CTextField(
                label: "Source",
                placeholder: "",
                text: $source,
                inputType: .genericText
            )
            .padding()

            Text("Stage")
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()

            HStack {
                Chip(text: "Saved", chipType: isSaved ? .black : .white) {
                    if isApplied {
                        isApplied.toggle()
                    }
                    isSaved.toggle()
                }

                Chip(text: "Applied", chipType: isApplied ? .black : .white) {
                    if isSaved {
                        isSaved.toggle()
                    }
                    isApplied.toggle()
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal)

            Spacer()

            CButton(
                text: "Save application",
                buttonType: .black,
                fullWidth: true,
                cornerRadius: 8
            ) {
                // TODO: Save company, role, source, and stage.
                vm.setRoot(.mainNavScreen)
            }
            .padding()
        }
    }
}

// MARK: - Gathering Info Loading Screen



#Preview {
    SubmitFirst()
}
