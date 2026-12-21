import Foundation

enum TransactionAmount {
    static func parse(_ input: String, allowZero: Bool = false) -> Decimal? {
        let text = input.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: ",", with: ".")
        guard text.wholeMatch(of: /[0-9]{1,16}(?:\.[0-9]{1,2})?/) != nil,
              let amount = Decimal(string: text, locale: Locale(identifier: "en_US_POSIX")),
              (allowZero || amount > 0) else { return nil }
        return amount
    }
}
