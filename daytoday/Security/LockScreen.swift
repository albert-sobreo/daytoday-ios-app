import SwiftUI
import UIKit

/// Covers the app while it's locked, and in the app switcher while the lock is on. The only dark screen.
struct LockScreen: View {
    private let lock = AppLock.shared

    var body: some View {
        VStack(spacing: 18) {
            Text("DAYTODAY").font(.barlow(22, .bold)).tracking(7).foregroundStyle(.white.opacity(0.7))
                .padding(.top, 40)
            Spacer()
            Image(systemName: "lock").font(.system(size: 34, weight: .medium))
                .frame(width: 92, height: 92)
                .background(.white.opacity(0.1), in: .rect(cornerRadius: 30))
                .overlay { RoundedRectangle(cornerRadius: 30).strokeBorder(.white.opacity(0.14)) }
                .accessibilityHidden(true)
            Text("Locked").font(.outfit(34, .bold)).accessibilityAddTraits(.isHeader)
            Text("Your balances stay hidden until you unlock. Even in the app switcher.")
                .font(.outfit(15)).foregroundStyle(.white.opacity(0.7))
                .multilineTextAlignment(.center).frame(maxWidth: 280)
            Spacer()
            Button { Task { await lock.unlock() } } label: {
                Label("Unlock with \(AppLock.methodName)", systemImage: AppLock.methodSymbol)
                    .textCase(.uppercase).font(.outfit(14, .bold)).tracking(1.6)
                    .foregroundStyle(Theme.ink)
                    .frame(maxWidth: 440, minHeight: 56)
                    .background(.white, in: .capsule)
                    .contentShape(.capsule)
            }
            .buttonStyle(.plain)
            .disabled(lock.isAuthenticating)
            .opacity(lock.isLocked ? 1 : 0)
        }
        .padding(.horizontal, 24).padding(.bottom, 24)
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            Color(hex: "#1D161E")
                .overlay {
                    RadialGradient(colors: [Color(hex: "#6B5B6E"), .clear], center: .init(x: 0.85, y: -0.05),
                                   startRadius: 0, endRadius: 460)
                }
                .ignoresSafeArea()
        }
    }
}

extension View {
    @ViewBuilder func appLockCover() -> some View {
        if AppLock.isOffered { modifier(AppLockCover()) } else { self }
    }
}

private struct AppLockCover: ViewModifier {
    @Environment(\.scenePhase) private var phase
    @AppStorage(AppLock.enabledKey) private var enabled = false
    private let lock = AppLock.shared

    func body(content: Content) -> some View {
        // Inactive is when iOS takes the app switcher picture. Skipped while the Face ID prompt itself is up.
        let show = lock.isLocked || (enabled && phase != .active && !lock.isAuthenticating)
        content
            .background(LockWindow(show: show))
            .onChange(of: phase, initial: true) { _, now in
                guard now == .active else { return }
                lock.cameBack()
                if lock.shouldAskOnItsOwn() { Task { await lock.unlock() } }
            }
    }
}

/// Shows the lock screen in its own window, so it also covers open sheets and alerts.
private struct LockWindow: UIViewRepresentable {
    let show: Bool

    func makeUIView(context: Context) -> Anchor { Anchor() }
    func updateUIView(_ view: Anchor, context: Context) { view.show = show }

    final class Anchor: UIView {
        var show = false { didSet { apply() } }
        private var cover: UIWindow?

        override func didMoveToWindow() {
            super.didMoveToWindow()
            apply()
        }

        private func apply() {
            guard let window, let scene = window.windowScene else { return }
            if show {
                if cover == nil {
                    let new = UIWindow(windowScene: scene)
                    new.windowLevel = .alert + 1
                    new.rootViewController = UIHostingController(rootView: LockScreen())
                    cover = new
                }
                cover?.isHidden = false
                window.endEditing(true)
            } else {
                cover?.isHidden = true
            }
        }
    }
}
