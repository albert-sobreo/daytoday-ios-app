import Foundation
import SwiftData

extension SchemaV1 {
    @Model nonisolated final class Store {
        var id: UUID = UUID()
        var name: String = ""
        /// "PG" for Puregold.
        var abbrev: String = ""
        var colorHex: String = "#1B7F3B"
        /// Grocery category keys in walking order.
        var aisleOrder: [String] = []
        /// Picked first when finishing the next trip here.
        var lastAccount: Account?

        @Relationship(deleteRule: .nullify, inverse: \Trip.store) var trips: [Trip]? = []
        @Relationship(deleteRule: .cascade, inverse: \PricePoint.store) var prices: [PricePoint]? = []

        init(name: String, abbrev: String, colorHex: String) {
            self.name = name
            self.abbrev = abbrev
            self.colorHex = colorHex
        }
    }

    /// Something you buy, remembered across trips.
    @Model nonisolated final class GroceryItem {
        var id: UUID = UUID()
        var name: String = ""
        /// Lowercased, no accents, for matching.
        var normalizedName: String = ""
        /// produce, dairy, pantry, meat, household...
        var categoryKey: String = "other"
        /// The person corrected the automatic category, so it's never guessed again.
        var categoryIsManual: Bool = false
        var defaultUnit: String = "pc"
        /// "itlog", "NESCAFE CLSC": learned from corrections.
        var aliases: [String] = []
        var barcodes: [String] = []
        var timesBought: Int = 0
        var lastBoughtAt: Date?

        @Relationship(deleteRule: .cascade, inverse: \PricePoint.item) var prices: [PricePoint]? = []
        @Relationship(deleteRule: .nullify, inverse: \TripEntry.item) var tripEntries: [TripEntry]? = []

        init(name: String, categoryKey: String = "other") {
            self.name = name
            self.normalizedName = Self.normalize(name)
            self.categoryKey = categoryKey
        }

        static func normalize(_ text: String) -> String {
            text.trimmingCharacters(in: .whitespacesAndNewlines)
                .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "en_US"))
        }
    }

    /// One planned or finished shopping trip. Nothing reaches Expenses until it's finished.
    @Model nonisolated final class Trip {
        var id: UUID = UUID()
        var name: String = ""
        var plannedDate: Date?
        var budget: Int?
        var statusRaw: String = "planned"
        var startedAt: Date?
        var finishedAt: Date?
        /// What the counter charged, in centavos. The cart total is only an estimate.
        var paidAmount: Int?
        var createdAt: Date = Date.now
        var store: Store?
        var paidFrom: Account?
        var entry: Entry?

        @Relationship(deleteRule: .cascade, inverse: \TripEntry.trip) var items: [TripEntry]? = []
        @Relationship(deleteRule: .cascade, inverse: \Receipt.trip) var receipt: Receipt?

        var status: TripStatus {
            get { TripStatus(rawValue: statusRaw) ?? .planned }
            set { statusRaw = newValue.rawValue }
        }

        init(name: String = "", plannedDate: Date? = nil, store: Store? = nil) {
            self.name = name
            self.plannedDate = plannedDate
            self.store = store
        }
    }

    /// One line on a trip.
    @Model nonisolated final class TripEntry {
        var id: UUID = UUID()
        var name: String = ""
        var quantity: Double = 1
        var unit: String = "pc"
        /// From the last price paid, in centavos.
        var estimatedPrice: Int?
        /// Scanned or typed in the store, in centavos.
        var actualPrice: Int?
        var stateRaw: String = "planned"
        /// Added in the store, not on the plan.
        var isExtra: Bool = false
        var matchRaw: String?
        var sortOrder: Int = 0
        var trip: Trip?
        var item: GroceryItem?

        var state: TripEntryState {
            get { TripEntryState(rawValue: stateRaw) ?? .planned }
            set { stateRaw = newValue.rawValue }
        }
        var match: MatchMethod? {
            get { matchRaw.flatMap(MatchMethod.init) }
            set { matchRaw = newValue?.rawValue }
        }

        init(name: String, quantity: Double = 1, unit: String = "pc", trip: Trip? = nil, item: GroceryItem? = nil) {
            self.name = name
            self.quantity = quantity
            self.unit = unit
            self.trip = trip
            self.item = item
        }
    }

    /// What an item cost at a store on a day.
    @Model nonisolated final class PricePoint {
        var id: UUID = UUID()
        var price: Int = 0
        /// pc, kg, pack.
        var perUnit: String = "pc"
        var date: Date = Date.now
        var sourceRaw: String = "typed"
        var item: GroceryItem?
        var store: Store?

        var source: PriceSource {
            get { PriceSource(rawValue: sourceRaw) ?? .typed }
            set { sourceRaw = newValue.rawValue }
        }

        init(price: Int, perUnit: String = "pc", date: Date = .now, item: GroceryItem? = nil, store: Store? = nil) {
            self.price = price
            self.perUnit = perUnit
            self.date = date
            self.item = item
            self.store = store
        }
    }
}
