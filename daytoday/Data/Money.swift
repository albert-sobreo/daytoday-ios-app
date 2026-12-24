import Foundation

/// Pesos from whole centavos. PHP only in version 1.
enum Money {
    /// "₱18,420", "₱89.75", "−₱2,140".
    static func peso(_ centavos: Int) -> String {
        (centavos < 0 ? "−" : "") + "₱" + number(centavos)
    }

    /// "18,420" or "89.75": no sign and no ₱.
    static func number(_ centavos: Int) -> String {
        let value = Decimal(abs(centavos)) / 100
        return value.formatted(.number.grouping(.automatic).precision(.fractionLength(centavos % 100 == 0 ? 0 : 2)))
    }

    /// For tiles: "₱3,240", "₱42.8k", "−₱12.4k".
    static func short(_ centavos: Int) -> String {
        guard abs(centavos) >= 1_000_000 else { return peso(centavos / 100 * 100) }
        let thousands = Double(abs(centavos)) / 100_000
        return (centavos < 0 ? "−₱" : "₱") + thousands.formatted(.number.precision(.fractionLength(0...1))) + "k"
    }
}

extension Account {
    /// Opening balance plus every entry on this account. A credit card's is negative: what you owe.
    var balance: Int {
        let own = (entries ?? []).reduce(0) { $0 + ($1.kind == .income ? $1.amount : -$1.amount) }
        let received = (transfersIn ?? []).reduce(0) { $0 + ($1.kind == .transfer ? $1.amount : 0) }
        return openingBalance + own + received
    }
}

/// What came in and went out in a month. Transfers are neither.
struct MonthTotals {
    var income = 0
    var expense = 0
    var count = 0

    init(_ entries: [Entry], month: Date, calendar: Calendar = .current) {
        for e in entries where calendar.isDate(e.date, equalTo: month, toGranularity: .month) {
            count += 1
            switch e.kind {
            case .income: income += e.amount
            case .expense: expense += e.amount
            case .transfer: break
            }
        }
    }
}
