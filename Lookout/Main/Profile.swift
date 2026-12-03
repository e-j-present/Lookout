//
//  Profile.swift
//  Lookout
//

import SwiftUI

struct Profile: View {
    @Bindable private var vm = ViewModel.shared
    private var accentTheme = AccentTheme.shared

    @State private var notificationsEnabled = true
    @State private var showingSearchPreferences = false
    @State private var targetRoles = "Product Manager, Data Analyst, UX Researcher"
    @State private var graduationDate = Self.date(year: 2027, month: 5)
    @State private var offerGoalDate = Self.date(year: 2026, month: 12)
    @State private var searchStage = SearchStage.alreadyApplying
    @State private var defaultReminder = ReminderLeadTime.oneDay
    @State private var activeSheet: ProfileSheet?
    @State private var showingLogOutConfirmation = false

    @State private var draftName = ""
    @State private var draftEmail = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Profile")
                    .font(.title)
                    .fontWeight(.bold)

                profileCard

                SettingsSection(title: "Search preferences") {
                    SettingsCard {
                        SettingsRow(
                            title: "Target roles",
                            value: rolesSummary
                        ) {
                            showingSearchPreferences = true
                        }
                        SettingsDivider()
                        SettingsRow(
                            title: "Graduation",
                            value: monthAndYear(graduationDate)
                        ) {
                            showingSearchPreferences = true
                        }
                        SettingsDivider()
                        SettingsRow(
                            title: "Offer goal",
                            value: monthAndYear(offerGoalDate)
                        ) {
                            showingSearchPreferences = true
                        }
                        SettingsDivider()
                        SettingsRow(
                            title: "Search stage",
                            value: searchStage.rawValue
                        ) {
                            showingSearchPreferences = true
                        }
                    }
                }

                SettingsSection(title: "Reminders") {
                    SettingsCard {
                        Toggle("Notifications", isOn: $notificationsEnabled)
                            .font(.body)
                            .padding(.horizontal, 14)
                            .frame(minHeight: 44)
                        SettingsDivider()
                        SettingsRow(
                            title: "Default reminder",
                            value: defaultReminder.rawValue
                        ) {
                            activeSheet = .defaultReminder
                        }
                    }
                }

                SettingsSection(title: "Personalization") {
                    SettingsCard {
                        AccentColorRow(color: accentTheme.accentColor) {
                            activeSheet = .accentColor
                        }
                    }
                }

                SettingsSection(title: "Files") {
                    SettingsCard {
                        SettingsRow(
                            title: "Resumes & cover letters",
                            value: fileCountDescription
                        ) {
                            activeSheet = .files
                        }
                    }
                }

                SettingsSection(title: "Account") {
                    SettingsCard {
                        SettingsRow(title: "Change password") {
                            activeSheet = .changePassword
                        }
                        SettingsDivider()
                        Button("Log out", role: .destructive) {
                            showingLogOutConfirmation = true
                        }
                        .buttonStyle(.plain)
                        .font(.body)
                        .foregroundStyle(.red)
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .padding(.horizontal, 14)
                    }
                }
            }
            .padding(.horizontal, 36)
            .padding(.top, 10)
            .padding(.bottom, 20)
        }
        .scrollIndicators(.hidden)
        .background(Color(.systemBackground))
        .tint(accentTheme.accentColor)
        .sheet(item: $activeSheet) { sheet in
            sheetContent(for: sheet)
        }
        .fullScreenCover(isPresented: $showingSearchPreferences) {
            SearchPreferences(
                targetRoles: targetRoles,
                graduationDate: graduationDate,
                offerGoalDate: offerGoalDate,
                searchStage: searchStage
            ) { roles, graduation, offerGoal, stage in
                targetRoles = roles.joined(separator: ", ")
                graduationDate = graduation
                offerGoalDate = offerGoal
                searchStage = stage
            }
        }
        .confirmationDialog(
            "Are you sure you want to log out?",
            isPresented: $showingLogOutConfirmation,
            titleVisibility: .visible
        ) {
            Button("Log out", role: .destructive) {
                vm.loggedInUser = nil
                vm.popToRoot()
            }
            Button("Cancel", role: .cancel) {}
        }
    }

    private var profileCard: some View {
        Button {
            draftName = displayedName
            draftEmail = displayedEmail
            activeSheet = .profile
        } label: {
            HStack(spacing: 12) {
                Text(initial)
                    .font(.title2)
                    .fontWeight(.semibold)
                    .frame(width: 46, height: 46)
                    .background(Color(.systemGray6), in: Circle())

                VStack(alignment: .leading, spacing: 1) {
                    Text(displayedName)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.primary)

                    Text(displayedEmail)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 8)
                SettingsChevron()
            }
            .padding(.horizontal, 14)
            .frame(minHeight: 72)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color(.systemGray4), lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens profile details")
    }

    @ViewBuilder
    private func sheetContent(for sheet: ProfileSheet) -> some View {
        switch sheet {
        case .profile:
            EditProfileSheet(
                name: $draftName,
                email: $draftEmail,
                onCancel: dismissSheet,
                onSave: saveProfile
            )
        case .targetRoles:
            TextSettingSheet(
                title: "Target roles",
                prompt: "Enter roles separated by commas",
                text: $targetRoles,
                onDone: dismissSheet
            )
        case .graduation:
            DateSettingSheet(
                title: "Graduation",
                date: $graduationDate,
                onDone: dismissSheet
            )
        case .offerGoal:
            DateSettingSheet(
                title: "Offer goal",
                date: $offerGoalDate,
                onDone: dismissSheet
            )
        case .searchStage:
            ChoiceSettingSheet(
                title: "Search stage",
                selection: $searchStage,
                onDone: dismissSheet
            )
        case .accentColor:
//            AccentColorSheet(onDone: dismissSheet)
            EmptyView()
        case .defaultReminder:
            ChoiceSettingSheet(
                title: "Default reminder",
                selection: $defaultReminder,
                onDone: dismissSheet
            )
        case .files:
            FilesSheet(materials: vm.uploadedMaterials, onDone: dismissSheet)
        case .changePassword:
            ChangePasswordSheet(onCancel: dismissSheet) { password in
                savePassword(password)
                dismissSheet()
            }
        }
    }

    private var displayedName: String {
        vm.loggedInUser?.name ?? "Guest"
    }

    private var displayedEmail: String {
        vm.loggedInUser?.email ?? "Not signed in"
    }

    private var initial: String {
        displayedName.first.map { String($0).uppercased() } ?? ""
    }

    private var rolesSummary: String {
        let roles = targetRoles
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        guard let firstRole = roles.first else {
            return "Not set"
        }

        if roles.count == 1 {
            return firstRole
        }

        let displayRoles = roles.map { role in
            role == "Product Manager" ? "PM" : role
        }

        if displayRoles.count == 2 {
            return displayRoles.joined(separator: ", ")
        }

        return "\(displayRoles[0]), \(displayRoles[1]) +\(displayRoles.count - 2)"
    }

    private var fileCountDescription: String {
        let count = vm.uploadedMaterials.count
        return count == 1 ? "1 file" : "\(count) files"
    }

    private func monthAndYear(_ date: Date) -> String {
        date.formatted(.dateTime.month(.abbreviated).year())
    }

    private func dismissSheet() {
        activeSheet = nil
    }

    private func saveProfile() {
        guard let currentUser = vm.loggedInUser else {
            dismissSheet()
            return
        }

        let trimmedName = draftName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedEmail = draftEmail.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty, !trimmedEmail.isEmpty else { return }

        let updatedUser = User(
            name: trimmedName,
            email: trimmedEmail,
            password: currentUser.password
        )
        replace(currentUser, with: updatedUser)
        dismissSheet()
    }

    private func savePassword(_ password: String) {
        guard let currentUser = vm.loggedInUser else { return }

        let updatedUser = User(
            name: currentUser.name,
            email: currentUser.email,
            password: password
        )
        replace(currentUser, with: updatedUser)
    }

    private func replace(_ currentUser: User, with updatedUser: User) {
        if let index = vm.users.firstIndex(where: {
            $0.email == currentUser.email && $0.password == currentUser.password
        }) {
            vm.users[index] = updatedUser
        }
        vm.loggedInUser = updatedUser
    }

    private static func date(year: Int, month: Int) -> Date {
        Calendar.current.date(from: DateComponents(year: year, month: month)) ?? Date()
    }
}

private enum ProfileSheet: String, Identifiable {
    case profile
    case accentColor
    case targetRoles
    case graduation
    case offerGoal
    case searchStage
    case defaultReminder
    case files
    case changePassword

    var id: String { rawValue }
}

enum SearchStage: String, CaseIterable, Identifiable {
    case justStarting = "Just starting"
    case alreadyApplying = "Already applying"
    case interviewing = "Interviewing"

    var id: String { rawValue }
}

private enum ReminderLeadTime: String, CaseIterable, Identifiable {
    case sameDay = "Same day"
    case oneDay = "1 day before"
    case threeDays = "3 days before"
    case oneWeek = "1 week before"

    var id: String { rawValue }
}

private struct SettingsSection<Content: View>: View {
    let title: LocalizedStringKey
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.footnote)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
                .textCase(.uppercase)

            content
        }
    }
}

private struct SettingsCard<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 0) {
            content
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color(.systemGray4), lineWidth: 1)
        }
    }
}

private struct SettingsRow: View {
    let title: LocalizedStringKey
    var value: String?
    let action: () -> Void

    init(
        title: LocalizedStringKey,
        value: String? = nil,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.value = value
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text(title)
                    .foregroundStyle(.primary)

                Spacer(minLength: 8)

                if let value {
                    Text(value)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                SettingsChevron()
            }
            .font(.body)
            .padding(.horizontal, 14)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

private struct AccentColorRow: View {
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Text("Accent color")
                    .foregroundStyle(.primary)

                Spacer()

                Circle()
                    .fill(color)
                    .frame(width: 24, height: 24)
                    .overlay {
                        Circle()
                            .stroke(Color(.systemGray4), lineWidth: 1)
                    }
                    .accessibilityHidden(true)

                SettingsChevron()
            }
            .font(.body)
            .padding(.horizontal, 14)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityValue("Selected color")
    }
}

private struct SettingsChevron: View {
    var body: some View {
        Image(systemName: "chevron.right")
            .font(.footnote)
            .fontWeight(.semibold)
            .foregroundStyle(Color(.systemGray2))
            .accessibilityHidden(true)
    }
}

private struct SettingsDivider: View {
    var body: some View {
        Divider()
            .padding(.leading, 14)
    }
}

private struct SheetHeader: View {
    let title: LocalizedStringKey
    let buttonTitle: LocalizedStringKey
    let action: () -> Void

    var body: some View {
        HStack {
            Text(title)
                .font(.title2)
                .fontWeight(.bold)

            Spacer()

            Button(buttonTitle, action: action)
                .foregroundStyle(.primary)
                .fontWeight(.semibold)
        }
    }
}

private struct EditProfileSheet: View {
    @Binding var name: String
    @Binding var email: String
    let onCancel: () -> Void
    let onSave: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SheetHeader(title: "Edit profile", buttonTitle: "Save", action: onSave)

            VStack(alignment: .leading, spacing: 8) {
                Text("Name")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                TextField("Name", text: $name)
                    .textContentType(.name)
                    .textFieldStyle(.roundedBorder)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Email")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                TextField("Email", text: $email)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .textFieldStyle(.roundedBorder)
            }

            Button("Cancel", role: .cancel, action: onCancel)
                .foregroundStyle(.secondary)

            Spacer()
        }
        .padding(24)
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }
}

private struct TextSettingSheet: View {
    let title: LocalizedStringKey
    let prompt: LocalizedStringKey
    @Binding var text: String
    let onDone: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SheetHeader(title: title, buttonTitle: "Done", action: onDone)
            TextField(prompt, text: $text, axis: .vertical)
                .textFieldStyle(.roundedBorder)
                .lineLimit(2...4)
            Text("Separate each role with a comma.")
                .font(.footnote)
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding(24)
        .presentationDetents([.height(260)])
        .presentationDragIndicator(.visible)
    }
}

private struct DateSettingSheet: View {
    let title: LocalizedStringKey
    @Binding var date: Date
    let onDone: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            SheetHeader(title: title, buttonTitle: "Done", action: onDone)
            DatePicker(
                title,
                selection: $date,
                displayedComponents: .date
            )
            .datePickerStyle(.graphical)
            .labelsHidden()
        }
        .padding(24)
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }
}

private struct ChoiceSettingSheet<Choice>: View where Choice: CaseIterable & Hashable & Identifiable & RawRepresentable, Choice.RawValue == String {
    let title: LocalizedStringKey
    @Binding var selection: Choice
    let onDone: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SheetHeader(title: title, buttonTitle: "Done", action: onDone)

            Picker(title, selection: $selection) {
                ForEach(Array(Choice.allCases)) { choice in
                    Text(choice.rawValue)
                        .tag(choice)
                }
            }
            .pickerStyle(.inline)
            .labelsHidden()

            Spacer()
        }
        .padding(24)
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }
}

private struct FilesSheet: View {
    let materials: [Material]
    let onDone: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SheetHeader(
                title: "Resumes & cover letters",
                buttonTitle: "Done",
                action: onDone
            )

            if materials.isEmpty {
                ContentUnavailableView(
                    "No files",
                    systemImage: "doc",
                    description: Text("Uploaded resumes and cover letters will appear here.")
                )
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(materials) { material in
                            HStack(spacing: 12) {
                                Image(systemName: "doc.text")
                                    .foregroundStyle(.secondary)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(material.title)
                                        .fontWeight(.medium)
                                    Text("\(material.type.rawValue) · \(material.uploadedDate)")
                                        .font(.footnote)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()
                            }
                            .padding(.vertical, 12)
                            Divider()
                        }
                    }
                }
            }
        }
        .padding(24)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}

private struct AccentColorSheet: View {
    private var accentTheme = AccentTheme.shared
    let onDone: () -> Void

    private let presets = [
        AccentPreset(name: "Black", hex: "#000000"),
        AccentPreset(name: "Blue", hex: "#0057D9"),
        AccentPreset(name: "Purple", hex: "#6D3ACF"),
        AccentPreset(name: "Pink", hex: "#C2185B"),
        AccentPreset(name: "Orange", hex: "#B54708"),
        AccentPreset(name: "Green", hex: "#16803A")
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            SheetHeader(
                title: "Accent color",
                buttonTitle: "Done",
                action: onDone
            )

            Text("Choose the color used for buttons, selected options, and other accents.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack(spacing: 16) {
                ForEach(presets) { preset in
                    Button {
                        accentTheme.setAccentHex(preset.hex)
                    } label: {
                        Circle()
                            .fill(Color(hex: preset.hex))
                            .frame(width: 40, height: 40)
                            .overlay {
                                if accentTheme.accentHex == preset.hex {
                                    Image(systemName: "checkmark")
                                        .fontWeight(.bold)
                                        .foregroundStyle(.white)
                                }
                            }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(preset.name)
                    .accessibilityAddTraits(
                        accentTheme.accentHex == preset.hex ? .isSelected : []
                    )
                }
            }

            ColorPicker(
                "Custom color",
                selection: Binding(
                    get: { accentTheme.accentColor },
                    set: { accentTheme.setAccentColor($0) }
                ),
                supportsOpacity: false
            )
            .font(.body)

            Spacer()
        }
        .padding(24)
        .presentationDetents([.height(330)])
        .presentationDragIndicator(.visible)
    }
}

private struct AccentPreset: Identifiable {
    let name: String
    let hex: String

    var id: String { hex }
}

private struct ChangePasswordSheet: View {
    @State private var newPassword = ""
    @State private var confirmation = ""

    let onCancel: () -> Void
    let onSave: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SheetHeader(title: "Change password", buttonTitle: "Cancel", action: onCancel)

            SecureField("New password", text: $newPassword)
                .textContentType(.newPassword)
                .textFieldStyle(.roundedBorder)

            SecureField("Confirm new password", text: $confirmation)
                .textContentType(.newPassword)
                .textFieldStyle(.roundedBorder)

            if !confirmation.isEmpty && newPassword != confirmation {
                Text("Passwords do not match.")
                    .font(.footnote)
                    .foregroundStyle(.red)
            }

            Button("Save password") {
                onSave(newPassword)
            }
            .buttonStyle(.borderedProminent)
            .disabled(newPassword.count < 8 || newPassword != confirmation)

            Spacer()
        }
        .padding(24)
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }
}

#Preview {
    Profile()
}
