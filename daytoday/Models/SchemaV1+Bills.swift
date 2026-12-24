import Foundation
import SwiftData

extension SchemaV1 {
    @Model nonisolated final class Bill {
        var id: UUID = UUID()
        /// "Meralco".
        var name: String = ""
        /// The built-in biller it was picked from.
        var billerKey: String?
        var kindRaw: String = "other"
        var colorHex: String = "#F26522"
        var amountTypeRaw: String = "varies"
        /// Centavos.
        var usualAmount: Int?
        var frequencyRaw: String = "monthly"
        var dueDay: Int = 1
        var remindDaysBefore: Int = 3
        var isAutoDebit: Bool = false
        var isArchived: Bool = false
        var accountNumberLast4: String = ""
        /// The account it's usually paid from.
        var payFrom: Account?
        /// Card bills: the card being paid. Paying one is a transfer to this account, not a new expense.
        var cardAccount: Account?
        var category: EntryCategory?

        @Relationship(deleteRule: .cascade, inverse: \BillPayment.bill) var payments: [BillPayment]? = []

        var kind: BillKind {
            get { BillKind(rawValue: kindRaw) ?? .other }
            set { kindRaw = newValue.rawValue }
        }
        var amountType: BillAmountType {
            get { BillAmountType(rawValue: amountTypeRaw) ?? .varies }
            set { amountTypeRaw = newValue.rawValue }
        }
        var frequency: RepeatFrequency {
            get { RepeatFrequency(rawValue: frequencyRaw) ?? .monthly }
            set { frequencyRaw = newValue.rawValue }
        }

        init(name: String, kind: BillKind, colorHex: String, dueDay: Int, billerKey: String? = nil) {
            self.name = name
            self.kindRaw = kind.rawValue
            self.colorHex = colorHex
            self.dueDay = dueDay
            self.billerKey = billerKey
        }
    }

    /// One period of a bill, so skipping, paying late and paying a different amount are all kept.
    @Model nonisolated final class BillPayment {
        var id: UUID = UUID()
        /// "2026-12".
        var periodKey: String = ""
        var dueDate: Date = Date.now
        var amountDue: Int?
        var statusRaw: String = "upcoming"
        var paidAmount: Int?
        var paidDate: Date?
        var bill: Bill?
        var entry: Entry?

        var status: BillStatus {
            get { BillStatus(rawValue: statusRaw) ?? .upcoming }
            set { statusRaw = newValue.rawValue }
        }

        init(bill: Bill, periodKey: String, dueDate: Date, amountDue: Int? = nil) {
            self.bill = bill
            self.periodKey = periodKey
            self.dueDate = dueDate
            self.amountDue = amountDue
        }
    }
}
