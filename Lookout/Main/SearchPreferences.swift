//
//  SearchPreferences.swift
//  Lookout
//

import SwiftUI

struct SearchPreferences: View {
    @Environment(\.dismiss) private var dismiss

    @State private var selectedRoles: Set<String>
    @State private var graduationDate: Date
    @State private var offerGoalDate: Date
    @State private var searchStage: SearchStage
    @State private var showingAddRole = false
    @State private var newRole = ""
    @State private var editingDate: PreferenceDate?

    private let standardRoles = [
        "Product Manager",
        "Data Analyst",
        "UX Researcher",
        "Software Engineer",
        "Consulting"
    ]
    private let onSave: ([String], Date, Date, SearchStage) -> Void

    init(
        targetRoles: String,
        graduationDate: Date,
        offerGoalDate: Date,
        searchStage: SearchStage,
        onSave: @escaping ([String], Date, Date, SearchStage) -> Void
    ) {
        let roles = targetRoles
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        _selectedRoles = State(initialValue: Set(roles))
        _graduationDate = State(initialValue: graduationDate)
        _offerGoalDate = State(initialValue: offerGoalDate)
        _searchStage = State(initialValue: searchStage)
        self.onSave = onSave
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                backButton
                    .padding(.bottom, 30)

                Text("Search preferences")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.bottom, 8)

                Text("Changes update your dashboard countdown and reminder pacing.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 24)

                rolePicker
                    .padding(.bottom, 24)

                datePickerRow(
                    title: "Graduation",
                    value: graduationDate
                ) {
                    editingDate = .graduation
                }
                .padding(.bottom, 16)

                datePickerRow(
                    title: "I want an offer by",
                    value: offerGoalDate
                ) {
                    editingDate = .offerGoal
                }
                .padding(.bottom, 22)

                searchStagePicker
            }
            .padding(.horizontal, 34)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
        .background(Color(.systemBackground))
        .safeAreaInset(edge: .bottom) {
            saveButton
        }
        .sheet(item: $editingDate) { field in
            MonthYearPickerSheet(
                title: field == .graduation ? "Graduation" : "Offer goal",
                date: dateBinding(for: field)
            )
        }
        .alert("Add another role", isPresented: $showingAddRole) {
            TextField("Role", text: $newRole)
            Button("Cancel", role: .cancel) {
                newRole = ""
            }
            Button("Add") {
                addRole()
            }
        } message: {
            Text("Enter the role you want to track.")
        }
    }

    private var backButton: some View {
        Button {
            dismiss()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "chevron.left")
                    .fontWeight(.semibold)
                Text("Profile")
            }
            .font(.body)
            .foregroundStyle(Color.lookoutAccent)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Back to Profile")
    }

    private var rolePicker: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text("Target roles")
                .font(.subheadline)
                .fontWeight(.medium)

            FlowLayout(horizontalSpacing: 8, verticalSpacing: 8) {
                ForEach(allVisibleRoles, id: \.self) { role in
                    roleButton(role)
                }

                Button {
                    showingAddRole = true
                } label: {
                    Label("More", systemImage: "plus")
                        .font(.body)
                        .padding(.horizontal, 14)
                        .frame(height: 42)
                        .foregroundStyle(.primary)
                        .background(
                            Capsule()
                                .stroke(
                                    Color(.systemGray2),
                                    style: StrokeStyle(lineWidth: 1, dash: [5])
                                )
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func roleButton(_ role: String) -> some View {
        let isSelected = selectedRoles.contains(role)

        return Button {
            if isSelected {
                selectedRoles.remove(role)
            } else {
                selectedRoles.insert(role)
            }
        } label: {
            Text(role)
                .font(.body)
                .padding(.horizontal, 14)
                .frame(height: 42)
                .foregroundStyle(isSelected ? .white : .primary)
                .background(
                    Capsule()
                        .fill(isSelected ? AccentTheme.shared.accentColor : Color(.systemBackground))
                )
                .overlay {
                    Capsule()
                        .stroke(
                            isSelected ? Color.clear : Color(.systemGray4),
                            lineWidth: 1
                        )
                }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func datePickerRow(
        title: LocalizedStringKey,
        value: Date,
        action: @escaping () -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)

            Button(action: action) {
                HStack {
                    Text(value.formatted(.dateTime.month(.wide).year()))
                        .foregroundStyle(.primary)

                    Spacer()

                    Image(systemName: "chevron.down")
                        .font(.footnote)
                        .fontWeight(.semibold)
                        .foregroundStyle(.secondary)
                }
                .font(.body)
                .padding(.horizontal, 14)
                .frame(maxWidth: .infinity, minHeight: 52)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color(.systemGray4), lineWidth: 1)
            }
        }
    }

    private var searchStagePicker: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text("Where are you in your search?")
                .font(.subheadline)
                .fontWeight(.medium)

            FlowLayout(horizontalSpacing: 8, verticalSpacing: 8) {
                ForEach(SearchStage.allCases) { stage in
                    let isSelected = searchStage == stage

                    Button {
                        searchStage = stage
                    } label: {
                        Text(stage.rawValue)
                            .font(.body)
                            .padding(.horizontal, 14)
                            .frame(height: 42)
                            .foregroundStyle(isSelected ? .white : .primary)
                            .background(
                                Capsule()
                                    .fill(isSelected ? AccentTheme.shared.accentColor : Color(.systemBackground))
                            )
                            .overlay {
                                Capsule()
                                    .stroke(
                                        isSelected ? Color.clear : Color(.systemGray4),
                                        lineWidth: 1
                                    )
                            }
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
        }
    }

    private var saveButton: some View {
        Button {
            onSave(
                orderedSelectedRoles,
                graduationDate,
                offerGoalDate,
                searchStage
            )
            dismiss()
        } label: {
            Text("Save changes")
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(AccentTheme.shared.accentColor, in: RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
        .disabled(selectedRoles.isEmpty)
        .opacity(selectedRoles.isEmpty ? 0.35 : 1)
        .padding(.horizontal, 34)
        .padding(.vertical, 12)
        .background(Color(.systemBackground))
    }

    private var allVisibleRoles: [String] {
        let customRoles = selectedRoles
            .filter { !standardRoles.contains($0) }
            .sorted()
        return standardRoles + customRoles
    }

    private var orderedSelectedRoles: [String] {
        let standardSelections = standardRoles.filter { selectedRoles.contains($0) }
        let customSelections = selectedRoles
            .filter { !standardRoles.contains($0) }
            .sorted()
        return standardSelections + customSelections
    }

    private func dateBinding(for field: PreferenceDate) -> Binding<Date> {
        switch field {
        case .graduation:
            return $graduationDate
        case .offerGoal:
            return $offerGoalDate
        }
    }

    private func addRole() {
        let trimmedRole = newRole.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedRole.isEmpty {
            selectedRoles.insert(trimmedRole)
        }
        newRole = ""
    }
}

private enum PreferenceDate: String, Identifiable {
    case graduation
    case offerGoal

    var id: String { rawValue }
}

private struct MonthYearPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var date: Date

    let title: LocalizedStringKey

    @State private var month: Int
    @State private var year: Int

    init(title: LocalizedStringKey, date: Binding<Date>) {
        self.title = title
        _date = date

        let components = Calendar.current.dateComponents([.month, .year], from: date.wrappedValue)
        _month = State(initialValue: components.month ?? 1)
        _year = State(initialValue: components.year ?? Calendar.current.component(.year, from: Date()))
    }

    var body: some View {
        VStack(spacing: 20) {
            HStack {
                Text(title)
                    .font(.title2)
                    .fontWeight(.bold)

                Spacer()

                Button("Done") {
                    save()
                }
                .foregroundStyle(Color.lookoutAccent)
                .fontWeight(.semibold)
            }

            HStack(spacing: 0) {
                Picker("Month", selection: $month) {
                    ForEach(1...12, id: \.self) { month in
                        Text(monthName(month))
                            .tag(month)
                    }
                }

                Picker("Year", selection: $year) {
                    ForEach(2025...2035, id: \.self) { year in
                        Text(String(year))
                            .tag(year)
                    }
                }
            }
            .pickerStyle(.wheel)
        }
        .padding(24)
        .presentationDetents([.height(360)])
        .presentationDragIndicator(.visible)
    }

    private func monthName(_ month: Int) -> String {
        let symbols = Calendar.current.monthSymbols
        guard symbols.indices.contains(month - 1) else { return "" }
        return symbols[month - 1]
    }

    private func save() {
        var components = Calendar.current.dateComponents([.day], from: date)
        components.year = year
        components.month = month
        components.day = min(components.day ?? 1, 28)

        if let updatedDate = Calendar.current.date(from: components) {
            date = updatedDate
        }
        dismiss()
    }
}

#Preview {
    SearchPreferences(
        targetRoles: "Product Manager, Data Analyst, UX Researcher",
        graduationDate: Calendar.current.date(
            from: DateComponents(year: 2027, month: 5)
        ) ?? Date(),
        offerGoalDate: Calendar.current.date(
            from: DateComponents(year: 2026, month: 12)
        ) ?? Date(),
        searchStage: .alreadyApplying
    ) { _, _, _, _ in }
}
