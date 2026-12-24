import SwiftUI
import SwiftData

@main struct MyApp: App {
    init() {
        FontRegistry.registerBundledFonts()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(AppStore.container)
    }
}
