import Foundation
import SwiftData

// The rest of the app uses these short names. When SchemaV2 arrives, only this file changes.
typealias Person = SchemaV1.Person
typealias Account = SchemaV1.Account
/// The plan calls it "Category"; that name clashes with the Objective-C runtime outside this target.
typealias EntryCategory = SchemaV1.EntryCategory
/// The one money record. The plan calls it "Transaction"; that name clashes with SwiftUI and StoreKit.
typealias Entry = SchemaV1.Entry
typealias Receipt = SchemaV1.Receipt
typealias RecurringRule = SchemaV1.RecurringRule
typealias MonthBudget = SchemaV1.MonthBudget
typealias Bill = SchemaV1.Bill
typealias BillPayment = SchemaV1.BillPayment
typealias Store = SchemaV1.Store
typealias GroceryItem = SchemaV1.GroceryItem
typealias Trip = SchemaV1.Trip
typealias TripEntry = SchemaV1.TripEntry
typealias PricePoint = SchemaV1.PricePoint

/// Every version of the data model, oldest first, and how to move between them.
nonisolated enum AppMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] { [SchemaV1.self] }
    static var stages: [MigrationStage] { [] }
}
