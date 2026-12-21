import SwiftUI
import Charts

struct BalanceCard: View {
    let data: FinanceSnapshot
    let monthly: Bool
    @State private var selectedDate: Date?

    private var selectedPoint: FinanceSnapshot.BalancePoint? {
        guard let selectedDate else { return nil }
        return data.history.min {
            abs($0.date.timeIntervalSince(selectedDate)) < abs($1.date.timeIntervalSince(selectedDate))
        }
    }

    var body: some View {
        PulseCard {
            VStack(alignment: .leading, spacing: Pulse.unit) {
                Group {
                    if let point = selectedPoint {
                        Text(point.date, format: .dateTime.day().month(.wide).year())
                    } else if monthly {
                        Label("Closing balance", systemImage: "waveform.path.ecg")
                    } else {
                        Label("Total balance", systemImage: "waveform.path.ecg")
                    }
                }
                .font(Pulse.caption).foregroundStyle(Pulse.muted)
                Text(selectedPoint?.balance ?? data.history.last?.balance ?? 0, format: .currency(code: "EUR"))
                    .font(Pulse.balance).monospacedDigit().minimumScaleFactor(0.65)
            }
            Chart {
                ForEach(data.history) { point in
                    AreaMark(x: .value("Date", point.date), y: .value("Balance", point.balance))
                        .foregroundStyle(LinearGradient(colors: [Pulse.violet.opacity(0.4), .clear],
                                                         startPoint: .top, endPoint: .bottom))
                    LineMark(x: .value("Date", point.date), y: .value("Balance", point.balance))
                        .foregroundStyle(Pulse.violet)
                        .lineStyle(StrokeStyle(lineWidth: 2.5, lineJoin: .round))
                }
                if let point = selectedPoint ?? (data.history.count == 1 ? data.history.first : nil) {
                    RuleMark(x: .value("Date", point.date))
                        .foregroundStyle(Pulse.muted)
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                    PointMark(x: .value("Date", point.date), y: .value("Balance", point.balance))
                        .foregroundStyle(Pulse.accent)
                }
            }
            .chartXSelection(value: $selectedDate)
            .chartYAxis(.hidden)
            .chartXAxis {
                AxisMarks(values: .automatic(desiredCount: 4)) { _ in
                    if monthly {
                        AxisValueLabel(format: .dateTime.day().month(.abbreviated))
                    } else {
                        AxisValueLabel(format: .dateTime.month(.abbreviated))
                    }
                }
            }
            .frame(height: 145)
            Divider()
            ViewThatFits(in: .horizontal) {
                HStack { totals }.fixedSize(horizontal: true, vertical: false)
                VStack(alignment: .leading, spacing: Pulse.inset) { totals }
            }
        }
    }

    @ViewBuilder private var totals: some View {
        VStack(alignment: .leading) {
            Label("Income", systemImage: "arrow.down.left").foregroundStyle(Pulse.income)
            Text(data.income, format: .currency(code: "EUR")).bold()
        }
        .padding(.trailing, Pulse.section)
        VStack(alignment: .leading) {
            Label("Expenses", systemImage: "arrow.up.right").foregroundStyle(Pulse.expense)
            Text(data.expenses, format: .currency(code: "EUR")).bold()
        }
    }
}

struct TransactionRow: View {
    let entry: Transaction

    var body: some View {
        let income = entry.type == .income
        let color = income ? Pulse.income : Pulse.expense
        HStack(spacing: Pulse.unit) {
            Image(systemName: income ? "arrow.down.left" : "arrow.up.right")
                .frame(width: 36, height: 36)
                .background(color.opacity(0.12), in: Circle())
                .foregroundStyle(color)
                .accessibilityHidden(true)
            VStack(alignment: .leading) {
                Text(entry.title).font(.headline)
                Text(entry.date, format: .dateTime.day().month().year())
                    .font(.caption).foregroundStyle(Pulse.muted)
            }
            Spacer()
            Text(income ? entry.amount : -entry.amount, format: .currency(code: "EUR"))
                .font(.subheadline.bold()).foregroundStyle(color)
        }
        .padding(Pulse.inset)
        .background(Pulse.surface, in: RoundedRectangle(cornerRadius: Pulse.radius))
        .accessibilityElement(children: .combine)
    }
}

struct ExchangeCard: View {
    let service: any ExchangeRateServiceProtocol
    @State private var rates: ExchangeRate?
    @State private var loading = false
    @State private var failed = false

    var body: some View {
        PulseCard {
            Label("Euro exchange rates", systemImage: "eurosign.circle").font(Pulse.heading)
            if let rates {
                Text("1 EUR · \(rates.date)").foregroundStyle(Pulse.muted)
                ForEach(rates.rates.keys.sorted(), id: \.self) { code in
                    if let rate = rates.rates[code] {
                        HStack {
                            Text(code)
                            Spacer()
                            Text(rate, format: .number.precision(.fractionLength(4))).monospacedDigit()
                        }
                    }
                }
            }
            if failed { Text("Couldn’t load rates. Please try again.") }
            Button {
                loading = true
                Task {
                    defer { loading = false }
                    do {
                        rates = try await service.fetchLatestRates(base: "EUR", symbols: ["USD", "GBP", "CHF"])
                        failed = false
                    } catch {
                        failed = true
                    }
                }
            } label: {
                if loading { ProgressView().tint(.white) } else { Text("Get latest rates") }
            }
            .disabled(loading)
            .buttonStyle(PulseButtonStyle())
        }
    }
}
