import SwiftUI

/// The switcher at the top of every screen: Groceries, Bills, Expenses.
struct AppSwitcher: View {
    var tint: Tint = .plain
    @Environment(Navigator.self) private var navigator

    var body: some View {
        HStack(spacing: 4) {
            ForEach(MiniApp.allCases) { app in
                let on = navigator.app == app
                Button { navigator.app = app } label: {
                    Text(app.name).textCase(.uppercase)
                        .font(.outfit(11.5, .semibold)).tracking(1.3)
                        .lineLimit(1).minimumScaleFactor(0.8)
                        .foregroundStyle(on ? tint.ink : (tint == .plain ? Theme.muted : tint.ink.opacity(0.7)))
                        .frame(maxWidth: .infinity, minHeight: 40)
                        .background {
                            if on {
                                RoundedRectangle(cornerRadius: 12).fill(.white)
                                    .shadow(color: Theme.ink.opacity(0.14), radius: 1.5, y: 1)
                            }
                        }
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .padding(4)
        .background(tint.track, in: .rect(cornerRadius: 16))
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Choose app")
    }
}

/// The frame every tab shares: a tinted header with the switcher on top, then the content.
struct Screen<Header: View, Content: View>: View {
    let tint: Tint
    /// A large faint number behind the header, like the day of the month on Today.
    var watermark: String?
    /// The first card sits over the bottom of the header.
    var overlaps = false
    @ViewBuilder let header: Header
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 14) {
                    AppSwitcher(tint: tint)
                    header.padding(.horizontal, 4)
                }
                .foregroundStyle(tint.ink)
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, tint == .plain ? 8 : (overlaps ? 60 : 24))
                .frame(maxWidth: 640)
                .frame(maxWidth: .infinity)
                .background { headerBackground }

                VStack(alignment: .leading, spacing: 18) { content }
                    .padding(.horizontal, 16)
                    .padding(.top, tint == .plain ? 10 : 20)
                    .frame(maxWidth: 640)
                    .padding(.top, overlaps ? -60 : 0)
            }
            .padding(.bottom, AppTabBar.clearance)
        }
        .background(Theme.page)
    }

    @ViewBuilder private var headerBackground: some View {
        // Reaches far above the header so pulling down never shows the page color.
        tint.fill.padding(.top, -1000)
        if let watermark {
            Color.clear
                .overlay(alignment: .topTrailing) {
                    Text(watermark)
                        .font(.barlow(320, .bold))
                        .foregroundStyle(tint.ink.opacity(0.08))
                        .fixedSize()
                        .offset(x: 34, y: 10)
                }
                .clipped()
                .padding(.top, -120)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }
}
