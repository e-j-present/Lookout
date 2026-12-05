//
//  MainNavScreen.swift
//  Lookout
//
import SwiftUI
struct MainNavScreen: View {
    @State var screen: MainScreen = .dashboard
    @State var showAddSheet: Bool = false

    var vm = ViewModel.shared
    
    var body: some View {
        VStack{
            // MARK: - Main Content
            if screen == .dashboard && vm.jobs.isEmpty{
                DashboardEmpty()
            } else if screen == .dashboard && !vm.jobs.isEmpty{
                DashboardFirstRun()
            } else if screen == .profile {
                Profile()
            }
            // MARK: - nav bar
            Divider()
                .padding(.vertical, 5)
            HStack{
                Spacer()
                
                // MARK: - Dashboard
                Button{
                    withAnimation {
                        screen = .dashboard
                    }
                } label: {
                    VStack{
                        Image(systemName: "rectangle.grid.2x2")
                            .font(.title)
                        Text("Dashboard")
                            .font(.footnote)
                    }
                    .foregroundStyle(AccentTheme.shared.accentColor)
                }
                Spacer()
                
                // MARK: - Add screen
                Button {
                    
                    } label: {
                        Image(systemName: "plus")
                            .font(.title)
                            .fontWeight(.semibold)
                            .foregroundStyle(.white)
                            .padding()
                            .background {
                                Circle()
                                    .fill(AccentTheme.shared.accentColor)
                                    
                            }
                            .shadow(radius: 5)
                    }
                    .simultaneousGesture(
                        LongPressGesture(minimumDuration: 2)
                            .onEnded{ _ in
                                vm.clearJobList()
                            }
                    )
                    // TODO: Remove tap gesture and add as regular button action. This is only here for the demo
                    .simultaneousGesture(
                        TapGesture()
                            .onEnded{ _ in
                                showAddSheet = true
                            }
                    )
                Spacer()
                
                // MARK: -  Profile
                Button{
                    withAnimation {
                        screen = .profile
                    }
                } label: {
                    VStack{
                        Image(systemName: "person.crop.circle")
                            .font(.title)
                        Text("Profile")
                            .font(.footnote)
                    }
                    .foregroundStyle(AccentTheme.shared.accentColor)
                }
                
                Spacer()
            }
            .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .navigationBarBackButtonHidden(true)
        .sheet(isPresented: $showAddSheet) {
            SheetView()
                .presentationDetents([.height(500)])
                .presentationDragIndicator(.visible)
        }
    }
}

#Preview {
   MainNavScreen()
  //  SheetView()
}
