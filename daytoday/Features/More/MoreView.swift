import SwiftUI
import SwiftData

/// The More tab. Each app adds its own settings above these in its build step; App settings are the same in all three.
struct MoreView: View {
    let tint: Tint
    @Query(filter: #Predicate<Account> { !$0.isArchived }) private var accounts: [Account]
    @Query private var categories: [EntryCategory]
    @Environment(\.scenePhase) private var phase
    @State private var needsICloudSignIn = false
    @AppStorage(AppLock.enabledKey) private var lockOn = false
    @AppStorage(AppLock.delayKey) private var lockDelay = 0

    var body: some View {
        Screen(tint: tint, overlaps: tint != .plain) {
            Text(tint == .plain ? "More" : "MORE")
                .font(tint == .plain ? .outfit(30, .bold) : .barlow(44, .bold))
                .padding(.top, tint == .plain ? 0 : 6)
                .accessibilityAddTraits(.isHeader)
        } content: {
            if needsICloudSignIn { notBackedUp }
            if AppLock.isOffered { privacy }
            section("Money") {
                NavigationLink { AccountsListView() } label: { row { value("Accounts", "\(accounts.count)") } }
                divider
                NavigationLink { CategoriesListView() } label: { row { value("Categories", "\(categories.count)") } }
            }
            .buttonStyle(.plain)
        }
        // Checked again on return, in case they went to Settings to sign in.
        .task(id: phase) { needsICloudSignIn = await AppStore.needsICloudSignIn() }
    }

    private var privacy: some View {
        section("Privacy") {
            row {
                Toggle(isOn: Binding(get: { lockOn }, set: { on in Task { await AppLock.shared.setEnabled(on) } })) {
                    Text(AppLock.methodName == "Passcode" ? "Passcode lock" : "\(AppLock.methodName) lock")
                }
                .tint(Theme.income)
                .disabled(!AppLock.isAvailable)
            }
            if !AppLock.isAvailable {
                Text("Set a passcode in iPhone Settings to use this.")
                    .font(.outfit(13)).foregroundStyle(Theme.muted).padding(.bottom, 12)
            }
            if lockOn {
                divider
                row {
                    Text("Lock after")
                    Spacer()
                    Picker("Lock after", selection: $lockDelay) {
                        ForEach(AppLock.delays, id: \.seconds) { Text($0.label).tag($0.seconds) }
                    }
                    .labelsHidden().tint(Theme.muted)
                }
            }
        }
    }

    private var notBackedUp: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "icloud.slash").font(.system(size: 18, weight: .semibold)).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text("Not backed up").font(.outfit(15, .semibold))
                Text("Your data is only on this phone. Sign in to iCloud in Settings to back it up.").font(.outfit(13))
            }
        }
        .foregroundStyle(Theme.warningInk)
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.warningFill, in: .rect(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }

    private var divider: some View { Theme.page.frame(height: 1) }

    private func section(_ title: String, @ViewBuilder _ rows: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionLabel(title).padding(.horizontal, 4)
            VStack(alignment: .leading, spacing: 0) { rows() }
                .padding(.horizontal, 16)
                .card(padding: 0)
        }
    }

    private func row(@ViewBuilder _ content: () -> some View) -> some View {
        HStack(spacing: 12) { content() }.font(.outfit(15)).frame(minHeight: 50).contentShape(.rect)
    }

    @ViewBuilder private func value(_ title: String, _ value: String) -> some View {
        Text(title)
        Spacer()
        Text(value).foregroundStyle(Theme.muted)
        Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(Theme.line)
            .accessibilityHidden(true)
    }
}

/// Every account, grouped by whose it is.
struct AccountsListView: View {
    @Query(sort: [SortDescriptor(\Person.sortOrder), SortDescriptor(\Person.createdAt)]) private var people: [Person]
    @Query(filter: #Predicate<Account> { !$0.isArchived }, sort: \Account.sortOrder) private var accounts: [Account]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                ForEach(people) { person in
                    let theirs = accounts.filter { $0.owner?.id == person.id }
                    if !theirs.isEmpty {
                        SectionLabel(person.isMe ? "Mine" : person.name)
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 84), spacing: 6, alignment: .leading)],
                                  alignment: .leading, spacing: 6) {
                            ForEach(theirs) { AccountTile(account: $0) }
                        }
                    }
                }
                if accounts.isEmpty {
                    EmptyCard(symbol: "wallet.bifold", title: "No accounts yet",
                              message: "Adding accounts comes with the Expenses build step.")
                }
            }
            .padding(16)
            .padding(.bottom, AppTabBar.clearance)
        }
        .frame(maxWidth: .infinity)
        .background(Theme.page)
        .navigationTitle("Accounts")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
    }
}

struct CategoriesListView: View {
    @Query(sort: \EntryCategory.sortOrder) private var categories: [EntryCategory]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                group("Spending", .expense)
                group("Income", .income)
            }
            .padding(16)
            .padding(.bottom, AppTabBar.clearance)
        }
        .background(Theme.page)
        .navigationTitle("Categories")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
    }

    private func group(_ title: String, _ kind: CategoryKind) -> some View {
        let list = categories.filter { $0.kind == kind }
        return VStack(alignment: .leading, spacing: 8) {
            SectionLabel(title).padding(.horizontal, 4)
            VStack(spacing: 0) {
                ForEach(list) { c in
                    HStack(spacing: 12) {
                        Image(systemName: c.icon).font(.system(size: 14, weight: .semibold)).foregroundStyle(.white)
                            .frame(width: 34, height: 34)
                            .background(Color(hex: c.colorHex), in: .rect(cornerRadius: 11))
                            .accessibilityHidden(true)
                        Text(c.name).font(.outfit(15, .medium))
                        Spacer()
                    }
                    .frame(minHeight: 50)
                    if c.id != list.last?.id { Theme.page.frame(height: 1) }
                }
            }
            .padding(.horizontal, 14)
            .card(padding: 0)
        }
    }
}
