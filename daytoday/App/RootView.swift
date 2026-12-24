import SwiftUI
import SwiftData

/// Onboarding on first launch, then the three apps.
struct RootView: View {
    static let onboardedKey = "didFinishOnboarding"

    @AppStorage(onboardedKey) private var onboarded = false
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var phase
    @State private var navigator = Navigator()
    @Query private var categories: [EntryCategory]

    var body: some View {
        Group {
            if onboarded {
                AppShell()
            } else {
                OnboardingView { start in
                    navigator.app = start
                    withAnimation { onboarded = true }
                }
            }
        }
        .environment(navigator)
        .font(.outfit(16))
        .foregroundStyle(Theme.ink)
        .tint(Theme.ink)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .appLockCover()
        // Runs again when iCloud brings in another device's starter categories, to merge them.
        .task(id: categories.count) { setUp() }
        .onChange(of: phase) { _, now in
            if now == .background { AppLock.shared.wentAway() }
        }
    }

    private func setUp() {
        do { try StoreSetup.run(in: context) } catch { print("Store setup failed: \(error)") }
    }
}

/// The current screen with the floating tab bar over it.
struct AppShell: View {
    @Environment(Navigator.self) private var navigator
    /// Screens already opened stay alive, so each keeps its scroll position and pushed pages.
    @State private var opened: Set<AppTab> = []

    var body: some View {
        @Bindable var navigator = navigator
        let current = navigator.tab
        ZStack {
            ForEach(AppTab.allCases.filter { $0 == current || opened.contains($0) }) { tab in
                NavigationStack { screen(tab).toolbarVisibility(.hidden, for: .navigationBar) }
                    .opacity(tab == current ? 1 : 0)
                    .allowsHitTesting(tab == current)
                    .accessibilityHidden(tab != current)
            }
        }
        .background(Theme.page)
        .overlay(alignment: .bottom) { AppTabBar() }
        .onChange(of: current, initial: true) { _, tab in opened.insert(tab) }
        .sheet(item: $navigator.adding) { AddSheet(app: $0) }
        .sensoryFeedback(.selection, trigger: current)
    }

    @ViewBuilder private func screen(_ tab: AppTab) -> some View {
        switch tab {
        case .trips: TripsView()
        case .history: TripHistoryView()
        case .prices: PricesView()
        case .today: BillsTodayView()
        case .bills: BillsListView()
        case .month: BillsMonthView()
        case .home: ExpensesHomeView()
        case .entries: EntriesView()
        case .analytics: AnalyticsView()
        case .groceriesMore: MoreView(tint: .mint)
        case .billsMore, .expensesMore: MoreView(tint: .plain)
        }
    }
}

/// Stands in for the New trip, New bill and New entry screens until their build steps.
struct AddSheet: View {
    let app: MiniApp
    @Environment(\.dismiss) private var dismiss

    private var message: String {
        switch app {
        case .groceries: "Planning a trip comes with the Groceries build step."
        case .bills: "Adding a bill comes with the Bills build step."
        case .expenses: "Expense, income and transfer come in the next build step."
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            EmptyCard(symbol: app.symbol, title: app.addLabel, message: message)
            PrimaryButton(title: "Close") { dismiss() }
        }
        .padding(20)
        .frame(maxHeight: .infinity, alignment: .top)
        .padding(.top, 12)
        .presentationDetents([.height(320)])
        .presentationDragIndicator(.visible)
        .presentationBackground(Theme.page)
    }
}
