import Foundation
import SwiftData

/// Version 1 of the data model. iCloud sync sets the rules every model here follows:
/// - every property has a default value or is optional, and nothing is marked unique;
/// - every relationship is optional and has an inverse;
/// - delete rules are only nullify or cascade.
///
/// SchemaTests checks these. Money is always whole centavos (₱89.75 is 8975).
/// After launch CloudKit only allows adding models and fields, never renaming or deleting them.
nonisolated enum SchemaV1: VersionedSchema {
    static var versionIdentifier: Schema.Version { Schema.Version(1, 0, 0) }

    static var models: [any PersistentModel.Type] {
        [Person.self, Account.self, EntryCategory.self,
         Entry.self, Receipt.self, RecurringRule.self, MonthBudget.self,
         Bill.self, BillPayment.self,
         Store.self, GroceryItem.self, Trip.self, TripEntry.self, PricePoint.self]
    }
}
