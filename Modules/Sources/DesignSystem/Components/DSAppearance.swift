import SwiftUI

extension View {
    /// Applies the design system app-wide. Call it once, on the app's root view,
    /// so every control, link, toolbar item and alert picks up `DSColor.accent`.
    public func dsAppearance() -> some View {
        tint(DSColor.accent)
    }
}
