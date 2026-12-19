import SwiftUI

/// A round button with one icon, such as pause. VoiceOver reads `label`.
public struct DSIconButton: View {
    private let icon: DSIcon
    private let label: LocalizedStringResource
    private let action: () -> Void
    @ScaledMetric(relativeTo: .body) private var size = DSSize.iconButton

    public init(_ icon: DSIcon, label: LocalizedStringResource, action: @escaping () -> Void) {
        self.icon = icon
        self.label = label
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Image(systemName: icon.rawValue)
                .dsTextStyle(.bodyEmphasis)
                .frame(width: size, height: size)
                .background(DSColor.fill, in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(label))
    }
}
