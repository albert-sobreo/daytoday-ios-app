import Testing
import SwiftData
import CoreData
import Foundation
@testable import daytoday

/// The rules iCloud sync sets for every model. A model that breaks one stops the store from opening once sync is on.
@MainActor struct SchemaTests {
    @Test func everyModelCanSyncWithICloud() throws {
        let model = try #require(NSManagedObjectModel.makeManagedObjectModel(for: SchemaV1.models))
        #expect(model.entities.count == 14)
        for entity in model.entities {
            let name = entity.name ?? "?"
            #expect(entity.uniquenessConstraints.isEmpty, "\(name) has a unique constraint")
            for (key, attribute) in entity.attributesByName {
                #expect(attribute.isOptional || attribute.defaultValue != nil, "\(name).\(key) needs a default value")
            }
            for (key, relationship) in entity.relationshipsByName {
                #expect(relationship.isOptional, "\(name).\(key) must be optional")
                #expect(relationship.inverseRelationship != nil, "\(name).\(key) needs an inverse")
                #expect(relationship.deleteRule != .denyDeleteRule, "\(name).\(key) can't use deny")
            }
        }
    }

    @Test func everyModelSavesAndLoads() throws {
        let context = ModelContext(try AppStore.makeContainer(inMemory: true))
        let account = Account(name: "GCash", kind: .ewallet, colorHex: "#007DFE")
        let bill = Bill(name: "Meralco", kind: .electricity, colorHex: "#F26522", dueDay: 3)
        let payment = BillPayment(bill: bill, periodKey: "2026-12", dueDate: .now)
        let entry = Entry(kind: .expense, amount: 8975, payee: "Meralco", account: account, source: .bill)
        let store = Store(name: "Puregold", abbrev: "PG", colorHex: "#1B7F3B")
        store.aisleOrder = ["produce", "dairy"]
        let item = GroceryItem(name: "Itlóg ")
        let trip = Trip(name: "Puregold run", store: store)
        let line = TripEntry(name: "Itlog", trip: trip, item: item)
        for m in [account, bill, payment, entry, store, item, trip, line] as [any PersistentModel] { context.insert(m) }
        payment.entry = entry
        bill.payFrom = account
        try context.save()

        #expect(item.normalizedName == "itlog")
        #expect(entry.billPayment?.bill?.name == "Meralco")
        #expect(account.billsPaidFromHere?.count == 1)
        #expect(try context.fetch(FetchDescriptor<Store>()).first?.aisleOrder == ["produce", "dairy"])

        // Deleting the entry reopens nothing by itself, but must never take the bill's history with it.
        context.delete(entry)
        try context.save()
        #expect(try context.fetchCount(FetchDescriptor<BillPayment>()) == 1)
        #expect(payment.entry == nil)
    }
}
