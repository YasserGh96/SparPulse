import SwiftUI

struct GoalEditor: View {
    let model: SavingsViewModel
    let draft: GoalDraft
    @Environment(\.dismiss) private var dismiss
    @State private var name: String
    @State private var amount: String
    @State private var saved: String
    @State private var hasDeadline: Bool
    @State private var deadline: Date
    @State private var failed = false

    init(model: SavingsViewModel, draft: GoalDraft) {
        self.model = model
        self.draft = draft
        let goal = draft.goal
        _name = State(initialValue: goal?.name ?? "")
        _amount = State(initialValue: draft.contributing ? "" : goal?.targetAmount.formatted(.number.grouping(.never)) ?? "")
        _saved = State(initialValue: goal?.currentAmount.formatted(.number.grouping(.never)) ?? "0")
        _hasDeadline = State(initialValue: goal?.deadline != nil)
        _deadline = State(initialValue: goal?.deadline ?? .now)
    }

    private var valid: Bool {
        guard let value = TransactionAmount.parse(amount) else { return false }
        if draft.contributing { return value <= (draft.goal?.remainingAmount ?? 0) }
        return !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
            TransactionAmount.parse(saved, allowZero: true) != nil
    }

    private var title: LocalizedStringKey {
        if draft.contributing { return "Add contribution" }
        return draft.goal == nil ? "New goal" : "Edit goal"
    }

    var body: some View {
        NavigationStack {
            Form {
                if draft.contributing, let goal = draft.goal {
                    Section {
                        Text(goal.name).font(Pulse.heading)
                        Text("\(goal.remainingAmount, format: .currency(code: "EUR")) remaining")
                        TextField("Contribution in EUR", text: $amount).keyboardType(.decimalPad)
                    } footer: {
                        Text("Enter up to the remaining amount. This updates your goal without creating a transaction.")
                    }
                } else {
                    TextField("Goal name", text: $name)
                    Section {
                        LabeledContent("Target") {
                            TextField("EUR", text: $amount).keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                        }
                        LabeledContent("Already saved") {
                            TextField("EUR", text: $saved).keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                        }
                    } footer: {
                        Text("Enter amounts in euros with up to two decimal places. The target must be greater than zero.")
                    }
                    Toggle("Set a target date", isOn: $hasDeadline)
                    if hasDeadline {
                        DatePicker("Target date", selection: $deadline, displayedComponents: .date)
                    }
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { Task { await save() } }
                        .disabled(!valid)
                }
            }
            .disabled(model.saving)
            .interactiveDismissDisabled(model.saving)
            .alert("Couldn’t save changes", isPresented: $failed) {
                Button("OK", role: .cancel) {}
            }
        }
    }

    private func save() async {
        guard valid, let value = TransactionAmount.parse(amount) else { return }
        do {
            if draft.contributing, let goal = draft.goal {
                try await model.contribute(value, to: goal.id)
            } else if let current = TransactionAmount.parse(saved, allowZero: true) {
                let goal = SavingsGoal(id: draft.goal?.id ?? draft.id, name: name,
                                       targetAmount: value, currentAmount: current,
                                       deadline: hasDeadline ? deadline : nil)
                try await model.save(goal)
            }
            dismiss()
        } catch {
            failed = true
        }
    }
}
