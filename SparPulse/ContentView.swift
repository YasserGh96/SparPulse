import SwiftUI

struct ContentView: View {
    let dependencies: DependencyContainer
    @State private var model: DashboardViewModel?
    @State private var demo = false
    @State private var failed = false
    @State private var selected = 0

    var body: some View {
        Group {
            if let model {
                tabs(model)
            } else if failed {
                ContentUnavailableView {
                    Label("Couldn’t load your data", systemImage: "exclamationmark.triangle")
                } actions: {
                    Button("Try again") { Task { await load() } }
                }
            } else {
                ProgressView()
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
            model = DashboardViewModel(snapshot: FinanceSnapshot(transactions: transactions, goals: goals))
        } catch {
            if !Task.isCancelled { failed = true }
        }
    }

    private func tabs(_ model: DashboardViewModel) -> some View {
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
                            Text("Explore six months of sample transactions and savings goals. Your own data stays separate.")
                                .foregroundStyle(Pulse.muted)
                            Button("Explore demo") { switchMode() }
                                .buttonStyle(PulseButtonStyle())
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
                        HStack {
                            Text("Recent activity").font(Pulse.heading)
                            Spacer()
                            Button("All transactions") { selected = 1 }
                        }
                        activity(Array(model.dashboard.transactions.prefix(4)))
                    }
                }
            }
            Tab("Transactions", systemImage: "list.bullet.rectangle", value: 1) {
                page("Transactions") { activity(data.transactions) }
            }
            Tab("Savings", systemImage: "target", value: 2) {
                page("Savings") {
                    if data.goals.isEmpty {
                        ContentUnavailableView("No savings goals", systemImage: "target")
                    }
                    ForEach(data.goals) { goal in
                        PulseCard {
                            HStack {
                                Text(goal.name).font(Pulse.heading)
                                Spacer()
                                Text(goal.progress, format: .percent.precision(.fractionLength(0)))
                                    .foregroundStyle(Pulse.accent)
                            }
                            ProgressView(value: goal.progress)
                            Text("\(goal.currentAmount, format: .currency(code: "EUR")) of \(goal.targetAmount, format: .currency(code: "EUR"))")
                                .font(Pulse.caption).foregroundStyle(Pulse.muted)
                        }
                    }
                }
            }
            Tab("Exchange", systemImage: "arrow.left.arrow.right", value: 3) {
                page("Exchange") { ExchangeCard(service: dependencies.exchangeRates) }
            }
        }
    }

    private func switchMode() {
        model = nil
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
                .frame(maxWidth: 680)
                .padding(Pulse.inset)
                .frame(maxWidth: .infinity)
            }
            .background(Pulse.background)
            .navigationTitle(title)
            .toolbar {
                if demo {
                    Button("Exit demo") { switchMode() }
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
