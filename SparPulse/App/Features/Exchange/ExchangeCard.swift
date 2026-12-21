import SwiftUI

struct ExchangeCard: View {
    @State private var model: ExchangeViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @FocusState private var editing: Bool

    init(service: any ExchangeRateServiceProtocol) {
        _model = State(initialValue: ExchangeViewModel(service: service))
    }

    var body: some View {
        PulseCard {
            currencyPicker("From", selection: $model.source)
            TextField("Amount", text: $model.amount)
                .keyboardType(.decimalPad)
                .focused($editing)
                .font(Pulse.balance)
                .monospacedDigit()
                .accessibilityLabel("Amount in \(model.source)")
            if model.input == nil && !model.amount.isEmpty {
                Text("Enter a nonnegative amount with up to two decimal places.")
                    .font(Pulse.caption).foregroundStyle(Pulse.expense)
            }
            HStack {
                Rectangle().fill(Pulse.muted.opacity(0.3)).frame(height: 1)
                Button {
                    model.swapCurrencies()
                } label: {
                    Image(systemName: "arrow.up.arrow.down")
                        .font(.headline)
                        .frame(width: 48, height: 48)
                        .background(Pulse.accent.opacity(0.12), in: Circle())
                }
                .accessibilityLabel("Swap currencies")
                Rectangle().fill(Pulse.muted.opacity(0.3)).frame(height: 1)
            }
            currencyPicker("To", selection: $model.destination)
            Group {
                if let result = model.result {
                    Text(result, format: .currency(code: model.destination))
                } else {
                    Text("—")
                }
            }
            .font(Pulse.balance).monospacedDigit().foregroundStyle(Pulse.accent)
            .contentTransition(reduceMotion ? .identity : .numericText())
            .animation(reduceMotion ? nil : .easeOut(duration: 0.18), value: model.result)
            .accessibilityLabel("Converted amount")
            .accessibilityValue(model.result?.formatted(.currency(code: model.destination)) ?? String(localized: "Unavailable"))
            if let rate = model.rate {
                Text("1 \(model.source) = \(rate, format: .number.precision(.fractionLength(0...6))) \(model.destination)")
                    .font(.headline)
            } else if !model.loading && !model.failed {
                Text("Rate unavailable for this pair.")
            }
        }
        .task { if model.rates == nil { await model.refresh() } }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { editing = false }
            }
        }
        PulseCard {
            if let rates = model.rates {
                Label("Frankfurter · \(rates.date)", systemImage: "calendar")
                    .font(Pulse.caption).foregroundStyle(Pulse.muted)
            }
            if model.failed {
                Text(model.rates == nil ? "Couldn’t load rates. Check your connection." : "Refresh failed. Showing the previous rates.")
            }
            Button {
                editing = false
                Task { await model.refresh() }
            } label: {
                if model.loading {
                    ProgressView().tint(.white).accessibilityLabel("Loading rates")
                } else {
                    Label("Refresh rates", systemImage: "arrow.clockwise")
                }
            }
            .buttonStyle(PulseButtonStyle())
            .disabled(model.loading)
        }
    }

    private func currencyPicker(_ title: LocalizedStringKey, selection: Binding<String>) -> some View {
        HStack {
            Text(title).foregroundStyle(Pulse.muted)
            Spacer()
            Picker(title, selection: selection) {
                ForEach(ExchangeViewModel.currencies, id: \.self) { code in
                    Text(code).tag(code)
                }
            }
            .pickerStyle(.menu)
        }
    }
}

#Preview {
    NavigationStack {
        ScrollView {
            VStack(spacing: Pulse.inset) {
                ExchangeCard(service: FrankfurterExchangeService())
            }
            .padding()
        }
        .background(Pulse.background)
        .navigationTitle("Exchange")
    }
    .tint(Pulse.accent)
}
