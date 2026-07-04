import SwiftData
import SwiftUI

@main
struct FocusUpApp: App {
    var body: some Scene {
        WindowGroup {
            MainGameView()
        }
        .modelContainer(SwiftDataManager.sharedContainer)
    }
}
