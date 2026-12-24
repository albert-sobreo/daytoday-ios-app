import SwiftUI

/// The floating glass bar: four tabs, and + in its own circle.
struct AppTabBar: View {
    /// Room to leave under a scrolling screen so its end clears the bar.
    static let clearance: CGFloat = 110

    @Environment(Navigator.self) private var navigator
    @Namespace private var selection

    var body: some View {
        let app = navigator.app
        HStack(spacing: 10) {
            HStack(spacing: 2) {
                ForEach(app.tabs) { tab in button(tab) }
            }
            .padding(4)
            .frame(height: 64)
            .glassEffect(.regular, in: .capsule)

            Button { navigator.adding = app } label: {
                Image(systemName: "plus")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 64, height: 64)
                    .background {
                        Circle().fill(Theme.ink)
                        Circle().fill(RadialGradient(colors: [.white.opacity(0.22), .clear],
                                                     center: .init(x: 0.3, y: 0), startRadius: 0, endRadius: 44))
                        Circle().strokeBorder(.white.opacity(0.25))
                    }
                    .shadow(color: Theme.ink.opacity(0.3), radius: 12, y: 8)
                    .contentShape(.circle)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(app.addLabel)
        }
        .frame(maxWidth: 480)
        .padding(.horizontal, 14)
        .padding(.top, 24)
        .frame(maxWidth: .infinity)
        .background {
            LinearGradient(colors: [Theme.page.opacity(0), Theme.page.opacity(0.9)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
                .allowsHitTesting(false)
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .animation(.snappy(duration: 0.25), value: navigator.tab)
    }

    private func button(_ tab: AppTab) -> some View {
        let on = navigator.tab == tab
        return Button { navigator.select(tab) } label: {
            VStack(spacing: 3) {
                Image(systemName: tab.symbol)
                    .font(.system(size: 18, weight: on ? .semibold : .medium))
                    .frame(height: 22)
                Text(tab.title).font(.outfit(11, on ? .bold : .medium)).lineLimit(1)
            }
            .foregroundStyle(on ? Theme.ink : Color(hex: "#5E5160"))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                if on { Capsule().fill(Theme.ink.opacity(0.08)).matchedGeometryEffect(id: "tab", in: selection) }
            }
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}
