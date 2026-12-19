import SwiftUI

/// The background every screen sits on. Fills the whole display, and on iPad
/// keeps the content a readable width, centred.
public struct DSScreen<Content: View>: View {
    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        content
            .frame(maxWidth: DSSize.contentMaxWidth)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(DSColor.background.ignoresSafeArea())
    }
}
