import Foundation

struct StarterCategory {
    let key: String, name: String, icon: String, hex: String
    var kind: CategoryKind = .expense

    /// What most households in the Philippines spend on and earn from. Keys are the same on every device
    /// and never change; names, icons and colors can be edited by the person.
    static let all: [StarterCategory] = [
        .init(key: "bills", name: "Bills", icon: "bolt", hex: "#F26522"),
        .init(key: "groceries", name: "Groceries", icon: "cart", hex: "#00A859"),
        .init(key: "food", name: "Food", icon: "fork.knife", hex: "#E4002B"),
        .init(key: "transport", name: "Transport", icon: "bus", hex: "#007DFE"),
        .init(key: "load", name: "Load & data", icon: "simcard", hex: "#0891B2"),
        .init(key: "rent", name: "Rent", icon: "house", hex: "#57534E"),
        .init(key: "family", name: "Family support", icon: "heart", hex: "#C2410C"),
        .init(key: "school", name: "School", icon: "graduationcap", hex: "#2563EB"),
        .init(key: "health", name: "Health", icon: "cross.case", hex: "#0F766E"),
        .init(key: "shopping", name: "Shopping", icon: "bag", hex: "#6B5B6E"),
        .init(key: "household", name: "Household", icon: "sofa", hex: "#CA8A04"),
        .init(key: "personal", name: "Personal care", icon: "scissors", hex: "#C026D3"),
        .init(key: "subscriptions", name: "Subscriptions", icon: "play.rectangle", hex: "#7C3AED"),
        .init(key: "contributions", name: "SSS & PhilHealth", icon: "building.columns", hex: "#65A30D"),
        .init(key: "giving", name: "Gifts & giving", icon: "gift", hex: "#9333EA"),
        .init(key: "fun", name: "Fun", icon: "sparkles", hex: "#A16207"),
        .init(key: "other", name: "Other", icon: "ellipsis", hex: "#79697B"),

        .init(key: "salary", name: "Salary", icon: "briefcase", hex: "#0067B1", kind: .income),
        .init(key: "bonus", name: "13th month & bonus", icon: "star", hex: "#CA8A04", kind: .income),
        .init(key: "remittance", name: "Remittance", icon: "paperplane", hex: "#0891B2", kind: .income),
        .init(key: "sideline", name: "Sideline & freelance", icon: "laptopcomputer", hex: "#7C3AED", kind: .income),
        .init(key: "business", name: "Business", icon: "storefront", hex: "#00A859", kind: .income),
        .init(key: "allowance", name: "Allowance", icon: "banknote", hex: "#D97706", kind: .income),
        .init(key: "gifts-received", name: "Gifts received", icon: "gift", hex: "#DB2777", kind: .income),
        .init(key: "refund", name: "Refunds", icon: "arrow.uturn.backward", hex: "#57534E", kind: .income),
        .init(key: "interest", name: "Interest", icon: "percent", hex: "#65A30D", kind: .income),
        .init(key: "other-income", name: "Other income", icon: "ellipsis", hex: "#79697B", kind: .income),
    ]
}

extension EntryCategory {
    /// Bills and Groceries save into these two, so they can be renamed but never deleted.
    var canDelete: Bool { builtInKey != "bills" && builtInKey != "groceries" }
}
