import SwiftUI

struct ContentView: View {
    let dependencies: DependencyContainer
    @State private var model: TransactionsViewModel?
    @State private var savings: SavingsViewModel?
    @State private var demo = false
    @State private var failed = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var textSize
    @State private var selected = 0

    var body: some View {
        Group {
            if let model, let savings {
                tabs(model, savings: savings)
            } else if failed {
                ContentUnavailableView {
                    Label("Couldn’t load your data", systemImage: "exclamationmark.triangle")
                } actions: {
                    Button("Try again") { Task { await load() } }
                }
            } else {
                ProgressView("Loading your data…")
            }
        }
        .tint(Pulse.accent)
        .task(id: demo) { await load() }
    }

    private func load() async {
        failed = false
        do {
            let source = try demo ? DependencyContainer.demo() : dependencies
            let transactions = try await source.transactions.fetchTransactions()
            let goals = try await source.savingsGoals.fetchGoals()
            guard !Task.isCancelled else { return }
            let snapshot = FinanceSnapshot(transactions: transactions, goals: goals)
            savings = SavingsViewModel(repository: source.savingsGoals, goals: goals)
            model = TransactionsViewModel(repository: source.transactions, snapshot: snapshot)
        } catch {
            if !Task.isCancelled { failed = true }
        }
    }

    private func tabs(_ transactions: TransactionsViewModel, savings: SavingsViewModel) -> some View {
        let model = transactions.dashboard
        @Bindable var dashboard = model
        let data = model.fullHistory
        return TabView(selection: $selected) {
            Tab("Home", systemImage: "house", value: 0) {
                page("Overview") {
                    if data.transactions.isEmpty {
                        PulseCard {
                            Label("SparPulse", systemImage: "waveform.path.ecg")
                                .font(Pulse.heading).foregroundStyle(Pulse.accent)
                            Text("Your finances at a glance").font(Pulse.balance)
                            Button("Manage transactions") { selected = 1 }
                                .buttonStyle(PulseButtonStyle())
                            if !demo {
                                Button("Explore demo") { switchMode() }
                                Text("Sample data stays separate from your transactions.")
                                    .font(Pulse.caption).foregroundStyle(Pulse.muted)
                            }
                        }
                    } else {
                        Picker("Period", selection: $dashboard.selectedMonth) {
                            Text("All time").tag(Date?.none)
                            ForEach(model.months, id: \.self) { month in
                                Text(month, format: .dateTime.month(.wide).year())
                                    .tag(Optional(month))
                            }
                        }
                        .pickerStyle(.menu)
                        .background(Pulse.surface, in: Capsule())
                        BalanceCard(data: model.dashboard, monthly: model.selectedMonth != nil)
                            .id(model.selectedMonth)
                            .transition(.opacity)
                        let layout = textSize.isAccessibilitySize
                            ? AnyLayout(VStackLayout(alignment: .leading))
                            : AnyLayout(HStackLayout())
                        layout {
                            Text("Recent activity").font(Pulse.heading)
                            if !textSize.isAccessibilitySize { Spacer() }
                            Button("All transactions") { selected = 1 }
                        }
                        activity(Array(model.dashboard.transactions.prefix(4)))
                    }
                }
            }
            Tab("Transactions", systemImage: "list.bullet.rectangle", value: 1) {
                TransactionsView(model: transactions, demo: demo, exitDemo: switchMode)
            }
            Tab("Savings", systemImage: "target", value: 2) {
                SavingsView(model: savings, demo: demo, exitDemo: switchMode)
            }
            Tab("Exchange", systemImage: "arrow.left.arrow.right", value: 3) {
                page("Exchange") { ExchangeCard(service: dependencies.exchangeRates) }
            }
        }
    }

    private func switchMode() {
        model = nil
        savings = nil
        selected = 0
        demo.toggle()
    }

    private func page<Content: View>(_ title: LocalizedStringKey,
                                     @ViewBuilder content: () -> Content) -> some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: Pulse.inset) {
                    content()
                }
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: model?.dashboard.selectedMonth)
                .frame(maxWidth: 680)
                .padding(Pulse.inset)
                .frame(maxWidth: .infinity)
            }
            .background(Pulse.background)
            .navigationTitle(title)
            .toolbar {
                if demo || model?.dashboard.fullHistory.transactions.isEmpty == false {
                    Button(demo ? "Exit demo" : "Explore demo") { switchMode() }
                }
            }
        }
    }

    @ViewBuilder
    private func activity(_ entries: [Transaction]) -> some View {
        if entries.isEmpty {
            ContentUnavailableView("No transactions", systemImage: "list.bullet.rectangle")
        } else {
            ForEach(entries) { entry in
                TransactionRow(entry: entry)
            }
        }
    }
}

#Preview("Dark") {
    if let source = try? DependencyContainer.demo() {
        ContentView(dependencies: source).preferredColorScheme(.dark)
    }
}

#Preview("Light") {
    if let source = try? DependencyContainer.demo() {
        ContentView(dependencies: source).preferredColorScheme(.light)
    }
}

#Preview("Large text") {
    if let source = try? DependencyContainer.demo() {
        ContentView(dependencies: source)
            .dynamicTypeSize(.accessibility2)
    }
}
