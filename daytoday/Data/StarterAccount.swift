import Foundation

/// The accounts offered in onboarding.
struct StarterAccount: Identifiable, Hashable {
    /// Fixed, so the same pick on two devices can be recognised as one account after they sync.
    let id: UUID
    let name: String
    let kind: AccountKind
    let hex: String

    static let all: [StarterAccount] = [
        .init(id: UUID(uuidString: "DA710DA7-0000-4000-8000-000000000001")!, name: "Cash", kind: .cash, hex: "#3F3F46"),
        .init(id: UUID(uuidString: "DA710DA7-0000-4000-8000-000000000002")!, name: "GCash", kind: .ewallet, hex: "#007DFE"),
        .init(id: UUID(uuidString: "DA710DA7-0000-4000-8000-000000000003")!, name: "Maya", kind: .ewallet, hex: "#00A859"),
        .init(id: UUID(uuidString: "DA710DA7-0000-4000-8000-000000000004")!, name: "Bank card", kind: .bank, hex: "#0038A8"),
    ]
}

/// The billers offered in onboarding. The full biller list comes with the Bills build step.
struct StarterBiller: Identifiable, Hashable {
    let key: String
    let name: String
    let hex: String
    var id: String { key }

    static let all: [StarterBiller] = [
        .init(key: "meralco", name: "Meralco", hex: "#F26522"),
        .init(key: "pldt", name: "PLDT", hex: "#E4002B"),
        .init(key: "maynilad", name: "Maynilad", hex: "#0072BC"),
        .init(key: "converge", name: "Converge", hex: "#6A2C91"),
        .init(key: "globe", name: "Globe", hex: "#0057B8"),
        .init(key: "smart", name: "Smart", hex: "#00A651"),
        .init(key: "manila-water", name: "Manila Water", hex: "#00A9E0"),
        .init(key: "netflix", name: "Netflix", hex: "#B4232C"),
    ]

    /// Billers picked in onboarding that still need an amount and a due date. They stay out of the database
    /// until then, so no bill ever has a made-up due date.
    static let waitingKey = "billersToSetUp"

    static func waiting(_ stored: String) -> [StarterBiller] {
        let keys = Set(stored.split(separator: ",").map(String.init))
        return all.filter { keys.contains($0.key) }
    }
}
