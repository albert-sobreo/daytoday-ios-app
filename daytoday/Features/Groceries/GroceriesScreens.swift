import SwiftUI
import SwiftData

struct TripsView: View {
    var body: some View {
        Screen(tint: .mint) {
            SectionLabel("Next trip", color: Tint.mint.ink).padding(.top, 6)
            Text("NO TRIP PLANNED").font(.barlow(54, .medium)).lineLimit(1).minimumScaleFactor(0.6)
                .accessibilityAddTraits(.isHeader)
            Text("Plan one when you need it. There's no weekly list to keep up.").font(.outfit(15))
        } content: {
            VStack(alignment: .leading, spacing: 10) {
                Text("PLANNED").font(.barlow(30, .bold)).accessibilityAddTraits(.isHeader)
                EmptyCard(symbol: "bag", title: "No planned trips",
                          message: "Each trip has its own items and estimated total. Nothing reaches Expenses until you finish it.")
            }
        }
    }
}

struct TripHistoryView: View {
    var body: some View {
        Screen(tint: .mint, overlaps: true) {
            Text("HISTORY").font(.barlow(44, .bold)).padding(.top, 6).accessibilityAddTraits(.isHeader)
        } content: {
            EmptyCard(symbol: "clock.arrow.circlepath", title: "No finished trips",
                      message: "Past trips by month, with what you bought and what you paid.")
        }
    }
}

struct PricesView: View {
    var body: some View {
        Screen(tint: .mint, overlaps: true) {
            Text("PRICES").font(.barlow(44, .bold)).padding(.top, 6).accessibilityAddTraits(.isHeader)
        } content: {
            EmptyCard(symbol: "tag", title: "No prices yet",
                      message: "The last price you paid for each item, per store.")
        }
    }
}
