import SwiftUI
import SwiftData

/// First launch: what the app is, accounts, bills to track, and which app to open.
struct OnboardingView: View {
    let finish: (MiniApp) -> Void

    private enum Step: Int, CaseIterable { case welcome, accounts, bills, start }

    @Environment(\.modelContext) private var context
    @State private var step = Step.welcome
    @State private var accounts: Set<StarterAccount> = Set(StarterAccount.all.prefix(2))
    @State private var billers: Set<StarterBiller> = []
    @State private var start = MiniApp.expenses
    @State private var saveFailed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            progress
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    switch step {
                    case .welcome: welcome
                    case .accounts: accountPicker
                    case .bills: billPicker
                    case .start: startPicker
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
            .padding(.horizontal, -20)
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
            PrimaryButton(title: step == .welcome ? "Get started" : step == .start ? "Open DayToDay" : "Continue") {
                step == .start ? save() : next()
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .frame(maxWidth: 560)
        .frame(maxWidth: .infinity)
        .background(Theme.page)
        .alert("Couldn't save your accounts", isPresented: $saveFailed) {} message: {
            Text("Check that your phone has free space, then try again.")
        }
    }

    private func next() {
        withAnimation(.snappy) { step = Step(rawValue: step.rawValue + 1) ?? .start }
    }

    private func save() {
        do {
            try StoreSetup.addAccounts(StarterAccount.all.filter(accounts.contains), in: context)
        } catch {
            saveFailed = true
            return
        }
        UserDefaults.standard.set(StarterBiller.all.filter(billers.contains).map(\.key).joined(separator: ","),
                                  forKey: StarterBiller.waitingKey)
        finish(start)
    }

    private var progress: some View {
        HStack(spacing: 6) {
            HStack(spacing: 6) {
                ForEach(Step.allCases, id: \.self) { s in
                    Capsule().fill(s.rawValue <= step.rawValue ? Theme.ink : Theme.line)
                        .frame(width: s == step ? 22 : 8, height: 6)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Step \(step.rawValue + 1) of \(Step.allCases.count)")
            Spacer()
            if step == .bills {
                Button("Skip") { billers = []; next() }
                    .font(.outfit(15, .semibold)).foregroundStyle(Theme.muted).buttonStyle(.plain)
            }
        }
        .frame(height: 32)
    }

    private func heading(_ title: String, _ subtitle: String, size: CGFloat = 30) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).font(.outfit(size, .bold)).accessibilityAddTraits(.isHeader)
            Text(subtitle).font(.outfit(15)).foregroundStyle(Theme.muted)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder private var welcome: some View {
        heading("Your groceries, your bills and your spending, in one place.",
                "Switch between them at the top. Whatever you pay ends up in Expenses on its own.", size: 34)
        VStack(spacing: 10) {
            intro(.groceries, "Plan a trip and check items off. Finish it and it's saved as spending.")
            intro(.bills, "Get reminded before Meralco or PLDT is due. Paid bills count as spending.")
            intro(.expenses, "See where your money went this month, all in one total.")
        }
    }

    private func intro(_ app: MiniApp, _ text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: app.symbol).font(.system(size: 17, weight: .medium))
                .frame(width: 40, height: 40)
                .background(Theme.chip, in: .rect(cornerRadius: 12))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(app.name).font(.outfit(15, .bold))
                Text(text).font(.outfit(13.5)).foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .card(padding: 14)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var accountPicker: some View {
        heading("What do you usually pay with?", "Pick all that apply. You can add more later.")
        VStack(spacing: 10) {
            ForEach(StarterAccount.all) { account in
                let on = accounts.contains(account)
                Button { accounts.formSymmetricDifference([account]) } label: {
                    HStack {
                        Text(account.name).font(.outfit(15, .semibold))
                        Spacer()
                        Image(systemName: on ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 23)).foregroundStyle(on ? Theme.ink : Color(hex: "#B5AAB6"))
                    }
                    .padding(.horizontal, 16)
                    .frame(minHeight: 60)
                    .choiceBox(on)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
    }

    @ViewBuilder private var billPicker: some View {
        heading("Which bills should we remind you about?",
                "Tap the ones you pay. You'll add the amount and due date when you open Bills.")
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 130), spacing: 8)], spacing: 8) {
            ForEach(StarterBiller.all) { biller in
                let on = billers.contains(biller)
                Button { billers.formSymmetricDifference([biller]) } label: {
                    Text(biller.name).font(.outfit(15, .semibold))
                        .foregroundStyle(on ? .white : Theme.ink)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(on ? Theme.ink : .white, in: .capsule)
                        .overlay { Capsule().strokeBorder(on ? Theme.ink : Theme.line) }
                        .contentShape(.capsule)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
    }

    @ViewBuilder private var startPicker: some View {
        heading("Where do you want to start?", "The app opens here first, then wherever you left off.")
        VStack(spacing: 10) {
            option(.groceries, "I mostly want to plan grocery trips.")
            option(.bills, "I mostly want bill reminders.")
            option(.expenses, "I want to see where my money goes.")
        }
    }

    private func option(_ app: MiniApp, _ text: String) -> some View {
        Button { start = app } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(app.name).font(.outfit(15, .bold))
                Text(text).font(.outfit(13.5)).foregroundStyle(Theme.muted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .choiceBox(start == app)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(start == app ? .isSelected : [])
    }
}

private extension View {
    func choiceBox(_ on: Bool) -> some View {
        background(.white, in: .rect(cornerRadius: 16))
            .overlay { RoundedRectangle(cornerRadius: 16).strokeBorder(on ? Theme.ink : Theme.chip, lineWidth: 2) }
            .contentShape(.rect)
    }
}
