import Foundation

// Stored as raw strings on the models (`kindRaw`, `statusRaw`...), so #Predicate can filter on them and
// CloudKit can sync them. Never rename a raw value after launch: old records keep the old text.

nonisolated enum AccountKind: String, Codable, CaseIterable, Sendable { case cash, bank, ewallet, credit, loan }
nonisolated enum CategoryKind: String, Codable, CaseIterable, Sendable { case expense, income }
nonisolated enum EntryKind: String, Codable, CaseIterable, Sendable { case expense, income, transfer }
/// What created an entry. Bills and trips never change a balance themselves: they create an entry and link to it.
nonisolated enum EntrySource: String, Codable, CaseIterable, Sendable { case manual, bill, trip, recurring }
nonisolated enum RepeatFrequency: String, Codable, CaseIterable, Sendable { case weekly, semimonthly, monthly, yearly }
/// Auto saves the entry on its date. Ask first waits for a yes.
nonisolated enum RecurringMode: String, Codable, CaseIterable, Sendable { case auto, askFirst }
nonisolated enum BillKind: String, Codable, CaseIterable, Sendable {
    case electricity, water, internet, phone, rent, card, loan, insurance, other
}
nonisolated enum BillAmountType: String, Codable, CaseIterable, Sendable { case fixed, varies }
nonisolated enum BillStatus: String, Codable, CaseIterable, Sendable { case upcoming, paid, skipped }
nonisolated enum TripStatus: String, Codable, CaseIterable, Sendable { case planned, shopping, finished, discarded }
nonisolated enum TripEntryState: String, Codable, CaseIterable, Sendable { case planned, inCart, bought, notBought }
nonisolated enum MatchMethod: String, Codable, CaseIterable, Sendable { case barcode, words, model, manual }
nonisolated enum PriceSource: String, Codable, CaseIterable, Sendable { case typed, scan, barcode, receipt }
