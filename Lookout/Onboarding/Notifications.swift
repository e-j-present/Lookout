//
//  Notifications.swift
//  Lookout
//
import SwiftUI

struct Notifications: View {

    var vm = ViewModel.shared

    var body: some View {
        VStack {
            PageBar(currentPage: 3, totalPages: 4, showBack: true) {
                vm.pop()
            }
                .padding()
            Image(.turnOnNotifications)
                .resizable()
                .frame(width: 350, height: 225)
            Text("Never miss a next step")
                .font(.system(size: 35))
                .bold()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
            Text("Get a heads-up before online assessments, interviews, and follow-ups are due.")
                .font(.callout)
                .foregroundStyle(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            Spacer()
            // Continue to the first application step after the notification choice
            CButton(text: "Turn on notifications", buttonType: .black, fullWidth: true, cornerRadius: 8){
                vm.push(.firstApplication)
            }
                .padding()
            Button("Not now") {
                vm.push(.noNotifs)
            }
            .foregroundStyle(AccentTheme.shared.accentColor)

        }
        .navigationBarBackButtonHidden(true)
    }
}

#Preview {
    Notifications()
}
