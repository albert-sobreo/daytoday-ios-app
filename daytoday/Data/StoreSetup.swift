import Foundation
import SwiftData

/// First-launch records, and merging the copies that appear when two devices make them before they sync.
enum StoreSetup {
    static let seededKey = "seededCategories"
    static let meID = UUID(uuidString: "DA710DA7-0000-4000-8000-0000000000FF")!

    /// Safe to run on every launch.
    static func run(in context: ModelContext, defaults: UserDefaults = .standard) throws {
        try seedCategories(in: context, defaults: defaults)
        try mergeCategories(in: context)
        try mergeMe(in: context)
        try mergeAccounts(in: context)
        if context.hasChanges { try context.save() }
    }

    /// Adds the starter list once per device, so categories deleted on purpose don't come back.
    private static func seedCategories(in context: ModelContext, defaults: UserDefaults) throws {
        guard !defaults.bool(forKey: seededKey) else { return }
        let existing = Set(try context.fetch(FetchDescriptor<EntryCategory>()).compactMap(\.builtInKey))
        if existing.isEmpty {
            for (i, s) in StarterCategory.all.enumerated() {
                context.insert(EntryCategory(name: s.name, icon: s.icon, colorHex: s.hex, kind: s.kind,
                                        builtInKey: s.key, sortOrder: i))
            }
            try context.save()
        }
        defaults.set(true, forKey: seededKey)
    }

    /// The person's own record ("Mine"), made the first time it's needed.
    @discardableResult
    static func me(in context: ModelContext) throws -> Person {
        let found = try context.fetch(FetchDescriptor<Person>(predicate: #Predicate { $0.isMe },
                                                              sortBy: [SortDescriptor(\.createdAt)]))
        if let first = found.first { return first }
        let me = Person(id: meID, name: "Mine", isMe: true)
        context.insert(me)
        return me
    }

    /// Adds the accounts picked in onboarding, skipping any that are already there.
    static func addAccounts(_ picks: [StarterAccount], in context: ModelContext) throws {
        let owner = try me(in: context)
        let existing = Set(try context.fetch(FetchDescriptor<Account>()).map(\.id))
        for (i, pick) in picks.enumerated() where !existing.contains(pick.id) {
            context.insert(Account(id: pick.id, name: pick.name, kind: pick.kind, colorHex: pick.hex,
                                   sortOrder: i, owner: owner))
        }
        try context.save()
    }

    // MARK: Merging
    // The oldest copy always wins, so every device picks the same one.

    private static func mergeCategories(in context: ModelContext) throws {
        let all = try context.fetch(FetchDescriptor<EntryCategory>(sortBy: [SortDescriptor(\.createdAt)]))
        var kept: [String: EntryCategory] = [:]
        for c in all {
            guard let key = c.builtInKey else { continue }
            guard let first = kept[key] else { kept[key] = c; continue }
            for e in c.entries ?? [] { e.category = first }
            for r in c.recurringRules ?? [] { r.category = first }
            for b in c.bills ?? [] { b.category = first }
            if first.monthlyBudget == nil { first.monthlyBudget = c.monthlyBudget }
            context.delete(c)
        }
    }

    private static func mergeMe(in context: ModelContext) throws {
        let all = try context.fetch(FetchDescriptor<Person>(predicate: #Predicate { $0.isMe },
                                                            sortBy: [SortDescriptor(\.createdAt)]))
        guard let first = all.first else { return }
        for extra in all.dropFirst() {
            for a in extra.accounts ?? [] { a.owner = first }
            context.delete(extra)
        }
    }

    /// Merges two copies of a starter account only while they still look the same. If one was renamed or given
    /// its own number or balance, they may be different real accounts, so both stay.
    private static func mergeAccounts(in context: ModelContext) throws {
        let all = try context.fetch(FetchDescriptor<Account>(sortBy: [SortDescriptor(\.createdAt)]))
        var kept: [UUID: [Account]] = [:]
        for a in all {
            guard let first = kept[a.id]?.first(where: {
                $0.name == a.name && $0.last4 == a.last4 && $0.kindRaw == a.kindRaw && $0.openingBalance == a.openingBalance
            }) else {
                // A different account under the same id gets its own, so lists can tell them apart.
                if kept[a.id] != nil { a.id = UUID() }
                kept[a.id, default: []].append(a)
                continue
            }
            for e in a.entries ?? [] { e.account = first }
            for e in a.transfersIn ?? [] { e.toAccount = first }
            for r in a.recurringRules ?? [] { r.account = first }
            for r in a.recurringTransfersIn ?? [] { r.toAccount = first }
            for b in a.billsPaidFromHere ?? [] { b.payFrom = first }
            for b in a.cardBills ?? [] { b.cardAccount = first }
            for s in a.storesLastPaidFromHere ?? [] { s.lastAccount = first }
            for t in a.trips ?? [] { t.paidFrom = first }
            context.delete(a)
        }
    }
}
