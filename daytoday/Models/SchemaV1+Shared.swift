import Foundation
import SwiftData

extension SchemaV1 {
    /// Whose money an account holds: you ("Mine"), or someone you manage accounts for (Mama, Kath).
    @Model nonisolated final class Person {
        var id: UUID = UUID()
        var name: String = ""
        var isMe: Bool = false
        var sortOrder: Int = 0
        var createdAt: Date = Date.now

        @Relationship(deleteRule: .nullify, inverse: \Account.owner) var accounts: [Account]? = []

        init(id: UUID = UUID(), name: String, isMe: Bool = false, sortOrder: Int = 0) {
            self.id = id
            self.name = name
            self.isMe = isMe
            self.sortOrder = sortOrder
        }
    }

    @Model nonisolated final class Account {
        var id: UUID = UUID()
        /// "GCash", "BDO Payroll".
        var name: String = ""
        var kindRaw: String = "cash"
        var last4: String = ""
        var colorHex: String = "#3F3F46"
        /// Centavos. Negative for what a credit card already owed when it was added.
        var openingBalance: Int = 0
        /// Credit cards only, in centavos.
        var creditLimit: Int?
        /// Credit cards only, 1...31.
        var statementDay: Int?
        var isArchived: Bool = false
        var sortOrder: Int = 0
        var createdAt: Date = Date.now
        var owner: Person?

        @Relationship(deleteRule: .nullify, inverse: \Entry.account) var entries: [Entry]? = []
        @Relationship(deleteRule: .nullify, inverse: \Entry.toAccount) var transfersIn: [Entry]? = []

        // Only here because iCloud needs both sides of every link.
        @Relationship(deleteRule: .nullify, inverse: \RecurringRule.account) var recurringRules: [RecurringRule]? = []
        @Relationship(deleteRule: .nullify, inverse: \RecurringRule.toAccount) var recurringTransfersIn: [RecurringRule]? = []
        @Relationship(deleteRule: .nullify, inverse: \Bill.payFrom) var billsPaidFromHere: [Bill]? = []
        @Relationship(deleteRule: .nullify, inverse: \Bill.cardAccount) var cardBills: [Bill]? = []
        @Relationship(deleteRule: .nullify, inverse: \Store.lastAccount) var storesLastPaidFromHere: [Store]? = []
        @Relationship(deleteRule: .nullify, inverse: \Trip.paidFrom) var trips: [Trip]? = []

        var kind: AccountKind {
            get { AccountKind(rawValue: kindRaw) ?? .cash }
            set { kindRaw = newValue.rawValue }
        }

        init(id: UUID = UUID(), name: String, kind: AccountKind, colorHex: String, last4: String = "",
             openingBalance: Int = 0, sortOrder: Int = 0, owner: Person? = nil) {
            self.id = id
            self.name = name
            self.kindRaw = kind.rawValue
            self.colorHex = colorHex
            self.last4 = last4
            self.openingBalance = openingBalance
            self.sortOrder = sortOrder
            self.owner = owner
        }
    }

    @Model nonisolated final class EntryCategory {
        var id: UUID = UUID()
        var name: String = ""
        /// SF Symbol name.
        var icon: String = "tag"
        var colorHex: String = "#79697B"
        var kindRaw: String = "expense"
        /// Set on starter categories, and the same on every device, so copies made on two devices can be merged.
        var builtInKey: String?
        /// Premium: a budget for this category, in centavos.
        var monthlyBudget: Int?
        var sortOrder: Int = 0
        var createdAt: Date = Date.now

        @Relationship(deleteRule: .nullify, inverse: \Entry.category) var entries: [Entry]? = []
        @Relationship(deleteRule: .nullify, inverse: \RecurringRule.category) var recurringRules: [RecurringRule]? = []
        @Relationship(deleteRule: .nullify, inverse: \Bill.category) var bills: [Bill]? = []

        var kind: CategoryKind {
            get { CategoryKind(rawValue: kindRaw) ?? .expense }
            set { kindRaw = newValue.rawValue }
        }

        init(name: String, icon: String, colorHex: String, kind: CategoryKind = .expense,
             builtInKey: String? = nil, sortOrder: Int = 0) {
            self.name = name
            self.icon = icon
            self.colorHex = colorHex
            self.kindRaw = kind.rawValue
            self.builtInKey = builtInKey
            self.sortOrder = sortOrder
        }
    }
}
