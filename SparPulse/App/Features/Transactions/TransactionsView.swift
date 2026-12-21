import SwiftUI

struct TransactionsView: View {
    @Bindable var model: TransactionsViewModel
    let demo: Bool
    let exitDemo: () -> Void
    @State private var draft: Transaction?
    @State private var pendingDeletion: Transaction?
    @State private var failed = false

    var body: some View {
        let entries = model.filtered
        NavigationStack {
            List {
                Picker("Category", selection: $model.category) {
                    Text("All categories").tag(TransactionCategory?.none)
                    ForEach(TransactionCategory.allCases) { category in
                        Text(category.rawValue).tag(Optional(category))
                    }
                }
                .listRowBackground(Pulse.surface)

                if entries.isEmpty {
                    if model.dashboard.fullHistory.transactions.isEmpty {
                        Button("Add your first transaction") { add() }
                            .buttonStyle(PulseButtonStyle())
                            .listRowBackground(Color.clear)
                    } else {
                        ContentUnavailableView("No matches", systemImage: "magnifyingglass",
                                               description: Text("Try another title or category."))
                            .listRowBackground(Color.clear)
                    }
                }

                ForEach(entries) { entry in
                    Button { draft = entry } label: {
                        TransactionRow(entry: entry)
                            .accessibilityHint("Opens the transaction editor")
                    }
                    .buttonStyle(.plain)
                    .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .swipeActions(allowsFullSwipe: false) {
                        Button("Delete", systemImage: "trash", role: .destructive) {
                            pendingDeletion = entry
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Pulse.background)
            .navigationTitle("Transactions")
            .searchable(text: $model.search, prompt: "Search titles")
            .toolbar {
                if demo { Button("Exit demo", action: exitDemo) }
                Button("Add transaction", systemImage: "plus", action: add)
            }
            .disabled(model.saving)
            .sheet(item: $draft) { entry in
                TransactionEditor(model: model, entry: entry)
            }
            .confirmationDialog("Delete transaction?", isPresented: Binding(
                get: { pendingDeletion != nil },
                set: { if !$0 { pendingDeletion = nil } }
            ), titleVisibility: .visible, presenting: pendingDeletion) { entry in
                Button("Delete", role: .destructive) {
                    Task {
                        do { try await model.delete(entry) }
                        catch { failed = true }
                    }
                }
            } message: { entry in
                Text(entry.title)
            }
            .alert("Couldn’t delete transaction", isPresented: $failed) {
                Button("OK", role: .cancel) {}
            }
        }
    }

    private func add() {
        draft = Transaction(title: "", amount: 0, type: .expense, category: model.category ?? .other)
    }
}

private struct TransactionEditor: View {
    let model: TransactionsViewModel
    @State private var entry: Transaction
    @State private var amount: String
    @State private var failed = false
    @Environment(\.dismiss) private var dismiss
    private let editing: Bool

    init(model: TransactionsViewModel, entry: Transaction) {
        self.model = model
        editing = entry.amount > 0
        _entry = State(initialValue: entry)
        _amount = State(initialValue: editing ? entry.amount.formatted(.number.grouping(.never)) : "")
    }

    private var title: String { entry.title.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            Form {
                Picker("Type", selection: $entry.type) {
                    Text("Expense").tag(TransactionType.expense)
                    Text("Income").tag(TransactionType.income)
                }
                .pickerStyle(.segmented)
                Section {
                    TextField("Title", text: $entry.title)
                        .accessibilityIdentifier("transaction.title")
                    TextField("Amount in EUR", text: $amount)
                        .accessibilityIdentifier("transaction.amount")
                        .keyboardType(.decimalPad)
                } footer: {
                    if !amount.isEmpty && TransactionAmount.parse(amount) == nil {
                        Text("Enter a positive amount with up to two decimal places.")
                    }
                }
                Picker("Category", selection: $entry.category) {
                    ForEach(TransactionCategory.allCases) { category in
                        Text(category.rawValue).tag(category)
                    }
                }
                DatePicker("Date", selection: $entry.date, displayedComponents: .date)
                Toggle("Recurring", isOn: $entry.isRecurring)
            }
            .navigationTitle(editing ? "Edit transaction" : "New transaction")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        guard let value = TransactionAmount.parse(amount) else { return }
                        entry.amount = value
                        entry.title = title
                        Task {
                            do {
                                try await model.save(entry)
                                dismiss()
                            } catch {
                                failed = true
                            }
                        }
                    }
                    .disabled(title.isEmpty || TransactionAmount.parse(amount) == nil)
                }
            }
            .disabled(model.saving)
            .interactiveDismissDisabled(model.saving)
            .alert("Couldn’t save transaction", isPresented: $failed) {
                Button("OK", role: .cancel) {}
            }
        }
    }
}

#Preview("Transactions") {
    let sample = MockDataProvider()
    if let source = try? DependencyContainer.demo(sample) {
        let snapshot = FinanceSnapshot(transactions: sample.transactions, goals: sample.goals)
        TransactionsView(model: TransactionsViewModel(repository: source.transactions, snapshot: snapshot),
                         demo: true, exitDemo: {})
    }
}
