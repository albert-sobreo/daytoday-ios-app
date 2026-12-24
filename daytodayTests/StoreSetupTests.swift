import Testing
import SwiftData
import Foundation
@testable import daytoday

@MainActor struct StoreSetupTests {
    let container: ModelContainer
    let context: ModelContext
    let defaults: UserDefaults

    init() throws {
        container = try AppStore.makeContainer(inMemory: true)
        context = ModelContext(container)
        defaults = UserDefaults(suiteName: "test-\(UUID().uuidString)")!
    }

    @Test func seedsOnceAndNeverBringsBackDeletedCategories() throws {
        try StoreSetup.run(in: context, defaults: defaults)
        let all = try context.fetch(FetchDescriptor<EntryCategory>())
        #expect(all.count == StarterCategory.all.count)
        #expect(Set(all.compactMap(\.builtInKey)).count == all.count)
        #expect(all.filter { !$0.canDelete }.count == 2)

        all.forEach(context.delete)
        try context.save()
        try StoreSetup.run(in: context, defaults: defaults)
        #expect(try context.fetchCount(FetchDescriptor<EntryCategory>()) == 0)
    }

    @Test func mergesCategoriesFromTwoDevicesIntoTheOldest() throws {
        let old = EntryCategory(name: "Food", icon: "tag", colorHex: "#000000", builtInKey: "food")
        old.createdAt = .now.addingTimeInterval(-100)
        let new = EntryCategory(name: "Food", icon: "tag", colorHex: "#000000", builtInKey: "food")
        let entry = Entry(kind: .expense, amount: 100, account: nil, category: new)
        for m in [old, new, entry] as [any PersistentModel] { context.insert(m) }
        try context.save()

        try StoreSetup.run(in: context, defaults: defaults)
        #expect(try context.fetchCount(FetchDescriptor<EntryCategory>()) == 1)
        #expect(entry.category?.id == old.id)
    }

    @Test func mergesTheSameStarterAccountButKeepsOnesThatDiffer() throws {
        let id = StarterAccount.all[3].id
        func bank(_ name: String, age: TimeInterval) -> Account {
            let a = Account(id: id, name: name, kind: .bank, colorHex: "#0038A8")
            a.createdAt = .now.addingTimeInterval(-age)
            context.insert(a)
            return a
        }
        let first = bank("Bank card", age: 300)
        let copy = bank("Bank card", age: 200)
        let bpi = bank("BPI", age: 100)
        let entry = Entry(kind: .income, amount: 5000, account: copy)
        context.insert(entry)
        try context.save()

        try StoreSetup.run(in: context, defaults: defaults)
        #expect(try context.fetchCount(FetchDescriptor<Account>()) == 2)
        #expect(entry.account?.persistentModelID == first.persistentModelID)
        #expect(bpi.id != first.id)
    }

    @Test func onboardingAccountsBelongToMeAndAreNotAddedTwice() throws {
        let picks = Array(StarterAccount.all.prefix(2))
        try StoreSetup.addAccounts(picks, in: context)
        try StoreSetup.addAccounts(picks, in: context)
        let accounts = try context.fetch(FetchDescriptor<Account>())
        #expect(accounts.count == 2)
        #expect(accounts.allSatisfy { $0.owner?.isMe == true })
    }
}
