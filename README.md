# SparPulse

A personal finance tracker for iOS built with SwiftUI, SwiftData and Swift Charts. Explore six months of sample activity, or start with an empty ledger and record your own transactions in euros.

<p align="center">
  <img src="docs/media/overview.png" width="23%" alt="Dashboard with balance history and cash flow">
  <img src="docs/media/transactions.png" width="23%" alt="Transaction list with category and title filters">
  <img src="docs/media/savings.png" width="23%" alt="Savings goals with contributions and target dates">
  <img src="docs/media/exchange.png" width="23%" alt="Exchange calculator showing the conversion and quote date">
</p>

## Try it in Xcode

Use **Xcode 27.2** with the **iOS 27.2** simulator runtime. The app uses Apple frameworks and requires no API key or bank account.

```sh
git clone https://github.com/YasserGh96/SparPulse.git
cd SparPulse
open SparPulse.xcodeproj
```

1. Select the **SparPulse** scheme and an iPhone 17 simulator running iOS 27.2.
2. Press **⌘R** and choose **Explore demo** on the overview screen.
3. Pick a month and drag across the balance chart. Edit a transaction, then return to Home to see the balance change.
4. Choose **Exit demo** to discard sample edits and return to your local store.

For an interactive preview inside Xcode, open [ContentView.swift](SparPulse/ContentView.swift), show the canvas and resume the Light or Dark preview. Both start with sample data.

<details>
<summary>Watch a short tour of the four tabs</summary>

<img src="docs/media/tour.gif" width="320" alt="Animated walkthrough of Overview, Transactions, Savings and Exchange">

</details>

## How the numbers work

| Screen | Behavior |
|---|---|
| Home | Income and expenses cover the selected period. The closing balance carries forward earlier transactions. |
| Transactions | Create, edit, search and filter entries. Swipe to delete with confirmation. The recurring flag is descriptive and does not schedule future entries. |
| Savings | Set a target, optional deadline and saved amount. Contributions update the goal independently of the ledger. |
| Exchange | Convert between ten currencies using a single set of EUR quotes. Swapping currencies recalculates locally. |

Personal transactions and goals stay in the local SwiftData store. Demo mode uses a separate in-memory store. The Exchange tab requests currency codes from [Frankfurter](https://api.frankfurter.app/latest) and performs the calculation on the device. It sends neither the entered amount nor ledger data. Check the displayed quote date before using a rate.

## Architecture

SwiftUI views observe feature models. The [dependency container](SparPulse/App/DI/DependencyContainer.swift) constructs the repositories and exchange service for the current session.

```mermaid
flowchart TD
    UI[SwiftUI tabs] --> T[TransactionsViewModel]
    T --> D[DashboardViewModel]
    D --> F[FinanceSnapshot]
    T --> TR[TransactionRepositoryProtocol]
    UI --> S[SavingsViewModel]
    S --> SR[SavingsGoalRepositoryProtocol]
    TR --> DB[SwiftData model actors]
    SR --> DB
    UI --> E[ExchangeViewModel]
    E --> API[ExchangeRateServiceProtocol]
    API --> FF[Frankfurter via URLSession]
```

- [Domain](SparPulse/App/Domain) defines value models, decimal input validation and service contracts.
- [Data](SparPulse/App/Data) contains persistence, networking and the reproducible demo generator.
- [Features](SparPulse/App/Features) contains dashboard, transaction, savings and exchange logic.
- [Design system](SparPulse/App/DesignSystem) provides adaptive colors, typography and reusable cards.

## Tests

Press **⌘U** in Xcode to run [Swift Testing unit tests](SparPulseTests) and [UI tests](SparPulseUITests). The suite uses in-memory stores and simulated network responses. UI tests use a Debug-only launch argument to start with an empty store.

The [GitHub Actions workflow](.github/workflows/ios.yml) runs on pushes to main and pull requests. Failed runs retain the Xcode result bundle for seven days.
