import Testing
import SwiftData
import Foundation
@testable import daytoday

@MainActor struct AppTests {
    private func defaults() -> UserDefaults { UserDefaults(suiteName: "test-\(UUID().uuidString)")! }

    @Test func money() {
        #expect(Money.peso(1_842_000) == "₱18,420")
        #expect(Money.peso(8975) == "₱89.75")
        #expect(Money.peso(-214_000) == "−₱2,140")
        #expect(Money.short(4_280_000) == "₱42.8k")
        #expect(Money.short(-5) == "₱0")
    }

    @Test func balancesCountEachKindOnce() throws {
        let context = ModelContext(try AppStore.makeContainer(inMemory: true))
        let bank = Account(name: "BDO", kind: .bank, colorHex: "#0033A0", openingBalance: 100_000)
        let card = Account(name: "RCBC", kind: .credit, colorHex: "#0B4EA2")
        context.insert(bank)
        context.insert(card)
        context.insert(Entry(kind: .income, amount: 50_000, account: bank))
        context.insert(Entry(kind: .expense, amount: 30_000, account: card))
        context.insert(Entry(kind: .transfer, amount: 20_000, account: bank, toAccount: card))
        try context.save()
        #expect(bank.balance == 130_000)
        #expect(card.balance == -10_000)
        let totals = MonthTotals(try context.fetch(FetchDescriptor<Entry>()), month: .now)
        #expect(totals.income == 50_000)
        #expect(totals.expense == 30_000)
    }

    @Test func navigatorRemembersTheLastAppAndEachTab() {
        let d = defaults()
        let nav = Navigator(defaults: d)
        #expect(nav.app == .expenses)
        nav.select(.prices)
        nav.app = .bills
        #expect(nav.tab == .today)
        nav.app = .groceries
        #expect(nav.tab == .prices)
        #expect(Navigator(defaults: d).app == .groceries)
    }

    @Test func lockWaitsOutItsDelay() {
        let d = defaults()
        d.set(true, forKey: AppLock.enabledKey)
        #expect(AppLock(defaults: d).isLocked)

        d.set(false, forKey: AppLock.enabledKey)
        let lock = AppLock(defaults: d)
        d.set(true, forKey: AppLock.enabledKey)
        d.set(60, forKey: AppLock.delayKey)
        let left = Date.now
        lock.wentAway(at: left)
        lock.cameBack(at: left.addingTimeInterval(30))
        #expect(!lock.isLocked)
        lock.wentAway(at: left)
        lock.cameBack(at: left.addingTimeInterval(61))
        #expect(lock.isLocked)
    }

    @Test func lockAsksOncePerVisit() {
        let d = defaults()
        d.set(true, forKey: AppLock.enabledKey)
        let lock = AppLock(defaults: d)
        #expect(lock.shouldAskOnItsOwn())
        // Cancelling the prompt makes the app active again. It shouldn't come straight back.
        #expect(!lock.shouldAskOnItsOwn())
        lock.wentAway()
        lock.cameBack()
        #expect(lock.shouldAskOnItsOwn())
    }
}
