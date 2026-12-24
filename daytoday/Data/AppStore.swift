import CloudKit
import Foundation
import SwiftData

/// The app's one database, on the phone.
enum AppStore {
    /// iCloud sync is left out for now, so this is nil and everything stays on this phone.
    /// To turn it on, set it to "iCloud.com.albert.daytoday" and add the iCloud (CloudKit) and
    /// Background Modes (remote notifications) capabilities. The models already follow CloudKit's rules.
    static let cloudContainerID: String? = nil

    /// True when sync is on but nobody is signed in to iCloud on this phone, so nothing is being backed up.
    static func needsICloudSignIn() async -> Bool {
        guard let cloudContainerID else { return false }
        return (try? await CKContainer(identifier: cloudContainerID).accountStatus()) != .available
    }

    static let container: ModelContainer = {
        do {
            return try makeContainer()
        } catch {
            fatalError("Could not open the data store: \(error)")
        }
    }()

    static func makeContainer(inMemory: Bool = false) throws -> ModelContainer {
        let schema = Schema(versionedSchema: SchemaV1.self)
        let cloud: ModelConfiguration.CloudKitDatabase =
            if !inMemory, let id = cloudContainerID { .private(id) } else { .none }
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory, cloudKitDatabase: cloud)
        return try ModelContainer(for: schema, migrationPlan: AppMigrationPlan.self, configurations: configuration)
    }
}
