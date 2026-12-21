import SwiftUI

struct SavingsView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let model: SavingsViewModel
    let demo: Bool
    let exitDemo: () -> Void
    @State private var editor: GoalDraft?
    @State private var deleting: SavingsGoal?
    @State private var failed = false

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: Pulse.inset) {
                    if model.goals.isEmpty {
                        ContentUnavailableView {
                            Label("No savings goals", systemImage: "target")
                        } actions: {
                            Button("Create a goal") { editor = GoalDraft() }
                                .buttonStyle(PulseButtonStyle())
                        }
                    }
                    ForEach(model.goals) { goal in
                        card(goal)
                    }
                }
                .frame(maxWidth: 680)
                .padding(Pulse.inset)
                .frame(maxWidth: .infinity)
            }
            .background(Pulse.background)
            .navigationTitle("Savings")
            .toolbar {
                if demo { Button("Exit demo", action: exitDemo) }
                Button("New goal", systemImage: "plus") { editor = GoalDraft() }
            }
            .disabled(model.saving)
            .sheet(item: $editor) { draft in
                GoalEditor(model: model, draft: draft)
            }
            .confirmationDialog("Delete savings goal?", isPresented: Binding(
                get: { deleting != nil },
                set: { if !$0 { deleting = nil } }
            ), titleVisibility: .visible, presenting: deleting) { goal in
                Button("Delete", role: .destructive) {
                    Task {
                        do { try await model.delete(goal.id) }
                        catch { failed = true }
                    }
                }
            } message: { goal in
                Text("This removes \(goal.name) and its progress. Transactions stay unchanged.")
            }
            .alert("Couldn’t delete goal", isPresented: $failed) {
                Button("OK", role: .cancel) {}
            }
        }
    }

    private func card(_ goal: SavingsGoal) -> some View {
        PulseCard {
            HStack {
                Text(goal.name).font(Pulse.heading)
                Spacer()
                Menu {
                    Button("Edit", systemImage: "pencil") { editor = GoalDraft(goal: goal) }
                    Button("Delete", systemImage: "trash", role: .destructive) { deleting = goal }
                } label: {
                    Image(systemName: "ellipsis.circle").font(.title2)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("Options for \(goal.name)")
            }
            Text("\(goal.currentAmount, format: .currency(code: "EUR")) of \(goal.targetAmount, format: .currency(code: "EUR"))")
                .font(.headline).monospacedDigit()
            ProgressView(value: goal.progress)
                .accessibilityLabel("Progress for \(goal.name)")
                .accessibilityValue(Text(goal.progress, format: .percent.precision(.fractionLength(0))))
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.3), value: goal.progress)
            if let deadline = goal.deadline {
                Text("Target date: \(deadline, format: .dateTime.day().month().year())")
                    .font(Pulse.caption).foregroundStyle(Pulse.muted)
            }
            if goal.remainingAmount > 0 {
                Button("Add contribution", systemImage: "plus.circle") {
                    editor = GoalDraft(goal: goal, contributing: true)
                }
                .font(.headline)
            } else {
                Label("Goal reached", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(Pulse.income)
            }
        }
    }
}

struct GoalDraft: Identifiable {
    let id = UUID()
    var goal: SavingsGoal?
    var contributing = false
}

#Preview {
    if let source = try? DependencyContainer.demo() {
        SavingsView(model: SavingsViewModel(repository: source.savingsGoals, goals: MockDataProvider().goals),
                    demo: true, exitDemo: {})
            .tint(Pulse.accent)
    }
}
