import SwiftUI
import SwiftData

struct MonthTitle: View {
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(Date.now, format: .dateTime.month(.wide)).font(.outfit(26, .bold))
            Text(Date.now, format: .dateTime.year()).font(.barlow(22, .medium)).foregroundStyle(Theme.muted)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

struct ExpensesHomeView: View {
    @Query private var entries: [Entry]
    @Query(filter: #Predicate<Account> { !$0.isArchived }, sort: \Account.sortOrder) private var accounts: [Account]

    private var mine: [Account] { accounts.filter { $0.owner?.isMe == true && $0.kind != .loan } }

    var body: some View {
        let totals = MonthTotals(entries, month: .now)
        let net = mine.reduce(0) { $0 + $1.balance }
        Screen(tint: .plain) {
            MonthTitle()
        } content: {
            VStack(spacing: 2) {
                SectionLabel("Spent this month")
                Text(Money.number(totals.expense))
                    .font(.barlow(84)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.5)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 36)
                    .overlay(alignment: .leading) {
                        Text("₱").font(.barlow(30, .medium)).foregroundStyle(Theme.muted).padding(.leading, 8)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Money.peso(totals.expense))
                Theme.line.frame(height: 1).padding(.vertical, 8)
                HStack {
                    stat("Income", totals.income, Theme.income)
                    Theme.line.frame(width: 1, height: 30)
                    stat("Expense", totals.expense, Theme.expense)
                    Theme.line.frame(width: 1, height: 30)
                    stat("Net balance", net, Theme.ink)
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline) {
                    SectionLabel("Balances · Mine")
                    Spacer()
                    Text(Money.peso(net)).font(.barlow(16)).monospacedDigit()
                }
                .padding(.horizontal, 4)
                if mine.isEmpty {
                    EmptyCard(symbol: "wallet.bifold", title: "No accounts yet",
                              message: "Cash, e-wallets and bank accounts show here with their balances.")
                } else {
                    ScrollView(.horizontal) {
                        HStack(spacing: 4) { ForEach(mine) { AccountTile(account: $0) } }
                    }
                    .scrollIndicators(.hidden)
                    .scrollClipDisabled()
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                SectionLabel("Recent").padding(.horizontal, 4)
                EmptyCard(symbol: "tray", title: "Nothing here yet",
                          message: "What you spend, paid bills and finished grocery trips all land here.")
            }
        }
    }

    private func stat(_ label: String, _ amount: Int, _ color: Color) -> some View {
        VStack(spacing: 2) {
            Text(label).textCase(.uppercase).font(.outfit(10, .semibold)).tracking(1.4).foregroundStyle(Theme.muted)
                .lineLimit(1).minimumScaleFactor(0.8)
            Text(Money.peso(amount)).font(.barlow(22)).monospacedDigit().foregroundStyle(color)
                .lineLimit(1).minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

struct EntriesView: View {
    @Query private var entries: [Entry]

    var body: some View {
        let totals = MonthTotals(entries, month: .now)
        Screen(tint: .plain) {
            MonthTitle()
            HStack {
                stat("Rows", "\(totals.count)")
                stat("In", Money.peso(totals.income))
                stat("Out", Money.peso(totals.expense))
            }
        } content: {
            EmptyCard(symbol: "tablecells", title: "No entries this month",
                      message: "Every expense, income and transfer, one row each.")
        }
    }

    private func stat(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).textCase(.uppercase).font(.outfit(10, .semibold)).tracking(1.6).foregroundStyle(Theme.muted)
            Text(value).font(.barlow(30, .medium)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

struct AnalyticsView: View {
    var body: some View {
        Screen(tint: .plain) {
            Text("Analytics").font(.outfit(26, .bold)).accessibilityAddTraits(.isHeader)
        } content: {
            EmptyCard(symbol: "chart.bar", title: "Not enough to chart yet",
                      message: "Once you have entries, this shows where the month went by category and by account.")
        }
    }
}
