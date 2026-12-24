import Foundation
import SwiftData

extension SchemaV1 {
    /// The one money record. Everything Bills and Groceries save ends up here, and only entries change a balance.
    @Model nonisolated final class Entry {
        var id: UUID = UUID()
        var kindRaw: String = "expense"
        /// Centavos, always positive.
        var amount: Int = 0
        var date: Date = Date.now
        var payee: String = ""
        var note: String = ""
        var sourceRaw: String = "manual"
        var createdAt: Date = Date.now
        var updatedAt: Date = Date.now
        /// Where an expense or transfer comes out of, and where income goes in.
        var account: Account?
        /// Transfers only: where the money goes.
        var toAccount: Account?
        var category: EntryCategory?
        var recurringRule: RecurringRule?

        @Relationship(deleteRule: .cascade, inverse: \Receipt.entry) var receipt: Receipt?
        @Relationship(deleteRule: .nullify, inverse: \BillPayment.entry) var billPayment: BillPayment?
        @Relationship(deleteRule: .nullify, inverse: \Trip.entry) var trip: Trip?

        var kind: EntryKind {
            get { EntryKind(rawValue: kindRaw) ?? .expense }
            set { kindRaw = newValue.rawValue }
        }
        var source: EntrySource {
            get { EntrySource(rawValue: sourceRaw) ?? .manual }
            set { sourceRaw = newValue.rawValue }
        }

        init(kind: EntryKind, amount: Int, date: Date = .now, payee: String = "", note: String = "",
             account: Account?, toAccount: Account? = nil, category: EntryCategory? = nil, source: EntrySource = .manual) {
            self.kindRaw = kind.rawValue
            self.amount = amount
            self.date = date
            self.payee = payee
            self.note = note
            self.account = account
            self.toAccount = toAccount
            self.category = category
            self.sourceRaw = source.rawValue
        }
    }

    @Model nonisolated final class Receipt {
        var id: UUID = UUID()
        @Attribute(.externalStorage) var imageData: Data?
        @Attribute(.externalStorage) var thumbnailData: Data?
        /// Premium: the total read from the photo, in centavos.
        var readTotal: Int?
        var takenAt: Date = Date.now
        var entry: Entry?
        var trip: Trip?

        init(imageData: Data?, thumbnailData: Data? = nil) {
            self.imageData = imageData
            self.thumbnailData = thumbnailData
        }
    }

    /// Salary, rent, a subscription: a template that makes an entry on each of its dates.
    @Model nonisolated final class RecurringRule {
        var id: UUID = UUID()
        var name: String = ""
        var kindRaw: String = "expense"
        var amount: Int = 0
        var payee: String = ""
        var frequencyRaw: String = "monthly"
        var dayOfMonth: Int = 1
        var nextDate: Date = Date.now
        var modeRaw: String = "askFirst"
        var isPaused: Bool = false
        var account: Account?
        var toAccount: Account?
        var category: EntryCategory?

        @Relationship(deleteRule: .nullify, inverse: \Entry.recurringRule) var entries: [Entry]? = []

        var kind: EntryKind {
            get { EntryKind(rawValue: kindRaw) ?? .expense }
            set { kindRaw = newValue.rawValue }
        }
        var frequency: RepeatFrequency {
            get { RepeatFrequency(rawValue: frequencyRaw) ?? .monthly }
            set { frequencyRaw = newValue.rawValue }
        }
        var mode: RecurringMode {
            get { RecurringMode(rawValue: modeRaw) ?? .askFirst }
            set { modeRaw = newValue.rawValue }
        }

        init(name: String, kind: EntryKind, amount: Int, frequency: RepeatFrequency, nextDate: Date) {
            self.name = name
            self.kindRaw = kind.rawValue
            self.amount = amount
            self.frequencyRaw = frequency.rawValue
            self.nextDate = nextDate
            self.dayOfMonth = Calendar.current.component(.day, from: nextDate)
        }
    }

    /// The budget for one month.
    @Model nonisolated final class MonthBudget {
        var id: UUID = UUID()
        /// "2026-12".
        var monthKey: String = ""
        var amount: Int = 0

        init(monthKey: String, amount: Int) {
            self.monthKey = monthKey
            self.amount = amount
        }
    }
}
