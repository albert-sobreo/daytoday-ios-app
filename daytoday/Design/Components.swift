import SwiftUI

/// The small uppercase label above a section.
struct SectionLabel: View {
    let text: String
    var color = Theme.muted

    init(_ text: String, color: Color = Theme.muted) {
        self.text = text
        self.color = color
    }

    var body: some View {
        Text(text).textCase(.uppercase)
            .font(.outfit(11, .semibold)).tracking(1.8)
            .foregroundStyle(color)
    }
}

struct PrimaryButton: View {
    let title: String
    var enabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title).textCase(.uppercase)
                .font(.outfit(13, .semibold)).tracking(2)
                .frame(maxWidth: .infinity, minHeight: 56)
                .foregroundStyle(.white)
                .background(Theme.ink, in: .rect(cornerRadius: 18))
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.35)
    }
}

extension View {
    func card(padding: CGFloat = 16) -> some View {
        self.padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            // The shadow is on the card's own shape, so what's inside doesn't cast one too.
            .background {
                RoundedRectangle(cornerRadius: 20).fill(Theme.card)
                    .shadow(color: Theme.ink.opacity(0.05), radius: 11, y: 7)
            }
    }
}

/// What a screen shows before it has anything in it.
struct EmptyCard: View {
    let symbol: String
    let title: String
    let message: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .semibold))
                .frame(width: 40, height: 40)
                .background(Theme.chip, in: .rect(cornerRadius: 12))
                .accessibilityHidden(true)
            Text(title).font(.outfit(17, .semibold)).padding(.top, 4)
            Text(message).font(.outfit(14)).foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Theme.ink)
        .card()
        .accessibilityElement(children: .combine)
    }
}

/// The brand-color square used everywhere for an account.
struct AccountTile: View {
    let account: Account

    private var subtitle: String {
        [account.kind == .credit ? "Credit" : nil, account.last4.isEmpty ? nil : "•• \(account.last4)"]
            .compactMap { $0 }.joined(separator: " ")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(account.name).font(.outfit(13, .semibold)).lineLimit(1)
            if !subtitle.isEmpty { Text(subtitle).font(.barlow(13)).opacity(0.75).lineLimit(1) }
            Spacer(minLength: 0)
            Text(Money.short(account.balance))
                .font(.barlow(19)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(.top, 10).padding(.bottom, 7).padding(.horizontal, 11)
        .foregroundStyle(.white)
        .shadow(color: .black.opacity(0.22), radius: 1, y: 1)
        .frame(width: 84, height: 76)
        .background {
            RoundedRectangle(cornerRadius: 21).fill(Color(hex: account.colorHex))
            RoundedRectangle(cornerRadius: 21)
                .fill(LinearGradient(colors: [.white.opacity(0.16), .clear], startPoint: .topLeading, endPoint: .center))
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(account.name), balance \(Money.peso(account.balance))")
    }
}
