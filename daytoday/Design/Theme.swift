import SwiftUI
import CoreText

/// Colors from the design canvas: Kuarta's light mauve, DueDay's per-screen tints. The app is light only;
/// the lock screen is the one dark screen.
enum Theme {
    static let page = Color(hex: "#F3F1F3")
    static let card = Color.white
    static let ink = Color(hex: "#0C090C")
    static let muted = Color(hex: "#79697B")
    static let chip = Color(hex: "#E7E4E7")
    static let line = Color(hex: "#D7D0D7")
    static let income = Color(hex: "#10B981")
    static let expense = Color(hex: "#F43F5E")
    static let warningInk = Color(hex: "#A85A00")
    static let warningFill = Color(hex: "#FCE8C8")
}

/// The header color of a screen, and the ink that goes on it.
struct Tint: Equatable {
    let fill: Color
    let ink: Color
    /// The switcher's track on this header.
    let track: Color

    static let plain = Tint(fill: Theme.page, ink: Theme.ink, track: Theme.chip)
    static let mint = Tint(fill: Color(hex: "#CDEBD8"), ink: Color(hex: "#14532D"), track: .white.opacity(0.5))
    static let blue = Tint(fill: Color(hex: "#C8DBF7"), ink: Color(hex: "#012868"), track: .white.opacity(0.5))
    static let lavender = Tint(fill: Color(hex: "#EEE9FB"), ink: Color(hex: "#3B2A7A"), track: .white.opacity(0.5))
}

extension Color {
    init(hex: String) {
        let v = UInt64(hex.trimmingCharacters(in: CharacterSet(charactersIn: "# ")), radix: 16) ?? 0x3F3F46
        self.init(.sRGB, red: Double((v >> 16) & 0xFF) / 255, green: Double((v >> 8) & 0xFF) / 255,
                  blue: Double(v & 0xFF) / 255, opacity: 1)
    }
}

// MARK: - Fonts

enum FontRegistry {
    /// Registers the bundled Outfit and Barlow Condensed (SIL Open Font License, see Fonts/OFL-*.txt).
    static func registerBundledFonts() {
        for url in Bundle.main.urls(forResourcesWithExtension: "ttf", subdirectory: nil) ?? [] {
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }
}

extension Font {
    /// Outfit, for all text.
    static func outfit(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        scaled("Outfit", size).weight(weight)
    }

    /// Barlow Condensed, for numbers and big headings.
    static func barlow(_ size: CGFloat, _ weight: Font.Weight = .semibold) -> Font {
        switch weight {
        case .bold, .heavy, .black: scaled("BarlowCondensed-Bold", size)
        case .semibold: scaled("BarlowCondensed-SemiBold", size)
        default: scaled("BarlowCondensed-Medium", size)
        }
    }

    /// Grows with Dynamic Type, except 40pt and up, which already fills its space.
    private static func scaled(_ name: String, _ size: CGFloat) -> Font {
        let style: Font.TextStyle
        switch size {
        case ..<11.5: style = .caption2
        case ..<12.5: style = .caption
        case ..<14: style = .footnote
        case ..<16: style = .subheadline
        case ..<18.5: style = .body
        case ..<21: style = .title3
        case ..<25: style = .title2
        case ..<31: style = .title
        case ..<40: style = .largeTitle
        default: return .custom(name, fixedSize: size)
        }
        return .custom(name, size: size, relativeTo: style)
    }
}
