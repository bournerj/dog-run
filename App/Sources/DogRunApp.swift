import DesignSystem
import SwiftUI

@main
struct DogRunApp: App {
    /// Built once for the app's lifetime.
    private let compositionRoot = CompositionRoot()

    var body: some Scene {
        WindowGroup {
            RootNavigation(compositionRoot: compositionRoot)
                .dsAppearance()
        }
    }
}
