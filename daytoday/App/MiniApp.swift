import SwiftUI

/// The three small apps the switcher picks between.
enum MiniApp: String, CaseIterable, Identifiable {
    case groceries, bills, expenses

    var id: String { rawValue }

    var name: String {
        switch self {
        case .groceries: "Groceries"
        case .bills: "Bills"
        case .expenses: "Expenses"
        }
    }

    var symbol: String {
        switch self {
        case .groceries: "cart"
        case .bills: "doc.text"
        case .expenses: "wallet.bifold"
        }
    }

    /// Four tabs each. The first is the app's home and the last is More.
    var tabs: [AppTab] {
        switch self {
        case .groceries: [.trips, .history, .prices, .groceriesMore]
        case .bills: [.today, .bills, .month, .billsMore]
        case .expenses: [.home, .entries, .analytics, .expensesMore]
        }
    }

    var addLabel: String {
        switch self {
        case .groceries: "Plan a new trip"
        case .bills: "Add a bill"
        case .expenses: "New entry"
        }
    }
}

enum AppTab: String, CaseIterable, Identifiable {
    case trips, history, prices, groceriesMore
    case today, bills, month, billsMore
    case home, entries, analytics, expensesMore

    var id: String { rawValue }

    var app: MiniApp { MiniApp.allCases.first { $0.tabs.contains(self) }! }

    var title: String {
        switch self {
        case .trips: "Trips"
        case .history: "History"
        case .prices: "Prices"
        case .today: "Today"
        case .bills: "Bills"
        case .month: "Month"
        case .home: "Home"
        case .entries: "Entries"
        case .analytics: "Analytics"
        case .groceriesMore, .billsMore, .expensesMore: "More"
        }
    }

    var symbol: String {
        switch self {
        case .trips: "bag"
        case .history: "clock.arrow.circlepath"
        case .prices: "tag"
        case .today, .home: "house"
        case .bills: "list.bullet"
        case .month: "calendar"
        case .entries: "tablecells"
        case .analytics: "chart.bar"
        case .groceriesMore, .billsMore, .expensesMore: "ellipsis"
        }
    }
}

/// Where the person is. Each app remembers its own tab, and the app reopens on the one used last.
@Observable
final class Navigator {
    static let lastAppKey = "lastApp"

    var app: MiniApp {
        didSet { defaults.set(app.rawValue, forKey: Self.lastAppKey) }
    }
    private var tabs: [MiniApp: AppTab] = [:]
    /// The + sheet that's open.
    var adding: MiniApp?

    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        app = defaults.string(forKey: Self.lastAppKey).flatMap(MiniApp.init) ?? .expenses
    }

    var tab: AppTab { tabs[app] ?? app.tabs[0] }

    func select(_ tab: AppTab) {
        tabs[tab.app] = tab
        if app != tab.app { app = tab.app }
    }
}
