//
//  AllReminders.swift
//  Lookout
//
import SwiftUI

/// Every reminder across all applications, soonest first (including overdue ones).
/// Tap a reminder to open its application, swipe it to the left to delete it.
struct AllReminders: View {
    @Bindable var vm = ViewModel.shared
    @Environment(\.dismiss) private var dismiss
    /// the reminder waiting for the user to confirm its deletion
    @State private var reminderToDelete: Reminder? = nil

    var body: some View {
        let reminders = vm.reminders

        ScrollView {
            VStack(alignment: .leading, spacing: 15) {
                HStack {
                    Text("All reminders")
                        .font(.title)
                        .fontWeight(.semibold)
                    Text("\(reminders.count)")
                        .foregroundStyle(.secondary)
                }

                if reminders.isEmpty {
                    Text("No reminders yet. Add one from any application.")
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(.tertiary, style: StrokeStyle(lineWidth: 1, dash: [10]))
                        )
                } else {
                    VStack(spacing: 0) {
                        ForEach(Array(reminders.enumerated()), id: \.element.id) { index, reminder in
                            SwipeToDelete {
                                reminderToDelete = reminder
                            } content: {
                                // tapping a reminder opens its job's application details
                                // (a tap gesture instead of a Button so swiping the row doesn't also count as a tap)
                                ReminderCard(reminder: reminder)
                                    .padding(.horizontal)
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        // replaces this screen, so back from the details goes to the dashboard
                                        vm.replaceTop(with: .applicationDetail(id: reminder.jobID))
                                    }
                                    .accessibilityAddTraits(.isButton)
                            }

                            if index < reminders.count - 1 {
                                Divider()
                            }
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay {
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(.gray.opacity(0.3), lineWidth: 1)
                    }
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .alert(
            "Delete this reminder?",
            isPresented: Binding(
                get: { reminderToDelete != nil },
                set: { if !$0 { reminderToDelete = nil } })
        ) {
            Button("Delete reminder", role: .destructive) {
                if let reminder = reminderToDelete {
                    withAnimation {
                        vm.deleteReminder(jobID: reminder.jobID, reminderID: reminder.id)
                    }
                }
                reminderToDelete = nil
            }
            Button("Cancel", role: .cancel) {
                reminderToDelete = nil
            }
        } message: {
            Text("This can't be undone.")
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    dismiss()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .fontWeight(.semibold)
                        Text("Dashboard")
                    }
                }
            }
        }
    }
}

#Preview {
    AllReminders()
}
