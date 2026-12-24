import SwiftUI
import SwiftData

struct BillsTodayView: View {
    @AppStorage(StarterBiller.waitingKey) private var waiting = ""

    var body: some View {
        let billers = StarterBiller.waiting(waiting)
        Screen(tint: .blue, watermark: Date.now.formatted(.dateTime.day())) {
            SectionLabel(Date.now.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()), color: Tint.blue.ink)
                .padding(.top, 6)
            Text("NO BILLS DUE").font(.barlow(54, .medium)).lineLimit(1).minimumScaleFactor(0.6)
                .accessibilityAddTraits(.isHeader)
            Text(billers.isEmpty ? "Add a bill and it shows here before it's due."
                                 : "Your bills start once they have a due date.")
                .font(.outfit(15))
        } content: {
            if billers.isEmpty {
                EmptyCard(symbol: "bell", title: "Nothing to pay yet",
                          message: "The next bill, what's left to cover this cutoff, and what you paid recently.")
            } else {
                BillersToSetUp(billers: billers)
            }
        }
    }
}

/// Billers picked in onboarding, waiting for an amount and a due date.
struct BillersToSetUp: View {
    let billers: [StarterBiller]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("TO SET UP").font(.barlow(30, .bold)).accessibilityAddTraits(.isHeader)
            VStack(spacing: 0) {
                ForEach(billers) { biller in
                    HStack(spacing: 12) {
                        RoundedRectangle(cornerRadius: 12).fill(Color(hex: biller.hex)).frame(width: 40, height: 40)
                            .overlay { Text(biller.name.prefix(1)).font(.outfit(17, .bold)).foregroundStyle(.white) }
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(biller.name).font(.outfit(16, .semibold))
                            Text("Needs an amount and due date").font(.outfit(13)).foregroundStyle(Theme.muted)
                        }
                        Spacer()
                    }
                    .frame(minHeight: 60)
                    .accessibilityElement(children: .combine)
                    if biller != billers.last { Theme.page.frame(height: 1) }
                }
            }
            .card(padding: 14)
        }
    }
}

struct BillsListView: View {
    @AppStorage(StarterBiller.waitingKey) private var waiting = ""
    @Query(filter: #Predicate<Bill> { !$0.isArchived }) private var bills: [Bill]

    var body: some View {
        let billers = StarterBiller.waiting(waiting)
        Screen(tint: .plain) {
            HStack(alignment: .lastTextBaseline) {
                Text("BILLS").font(.barlow(60, .medium)).accessibilityAddTraits(.isHeader)
                Spacer()
                SectionLabel(bills.count == 1 ? "1 account" : "\(bills.count) accounts")
            }
        } content: {
            if billers.isEmpty {
                EmptyCard(symbol: "list.bullet", title: "No bills yet",
                          message: "Meralco, PLDT, credit cards: every bill you pay, in one list.")
            } else {
                BillersToSetUp(billers: billers)
            }
        }
    }
}

struct BillsMonthView: View {
    var body: some View {
        Screen(tint: .lavender) {
            VStack(alignment: .leading, spacing: 0) {
                Text(Date.now.formatted(.dateTime.month(.wide)).uppercased()).font(.barlow(60, .medium))
                    .lineLimit(1).minimumScaleFactor(0.6)
                    .accessibilityAddTraits(.isHeader)
                SectionLabel(Date.now.formatted(.dateTime.year()), color: Tint.lavender.ink)
            }
            .padding(.top, 6)
            Text("0 BILLS · ₱0").font(.barlow(22))
        } content: {
            EmptyCard(symbol: "calendar", title: "Nothing due this month",
                      message: "Due dates, paydays and the 1–15 and 16–30 cutoffs on one calendar.")
        }
    }
}
