import SwiftUI

/// The main call to action on a screen. Full width, solid accent fill.
///
/// While `isBusy` it shows a spinner beside the label and ignores taps.
/// Disabled, it dims and says why through its label.
public struct DSPrimaryButton: View {
    private let title: LocalizedStringResource
    private let isBusy: Bool
    private let action: () -> Void
    @Environment(\.isEnabled) private var isEnabled
    @ScaledMetric(relativeTo: .body) private var height = DSSize.button

    public init(_ title: LocalizedStringResource, isBusy: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.isBusy = isBusy
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: DSSpacing.xs) {
                if isBusy {
                    ProgressView()
                        .tint(DSColor.onAccent)
                        .accessibilityLabel(Text(DSStrings.loading))
                }
                Text(title).dsTextStyle(.bodyEmphasis, color: DSColor.onAccent)
            }
            .frame(maxWidth: .infinity, minHeight: height)
            .background(DSColor.accent.opacity(isEnabled ? 1 : 0.4), in: RoundedRectangle(cornerRadius: DSRadius.button))
        }
        .buttonStyle(.plain)
        .disabled(isBusy)
    }
}

/// The quieter button beside a primary one: Retry, Courses, Restart.
public struct DSSecondaryButton: View {
    private let title: LocalizedStringResource
    private let action: () -> Void
    @ScaledMetric(relativeTo: .body) private var height = DSSize.button

    public init(_ title: LocalizedStringResource, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Text(title)
                .dsTextStyle(.bodyEmphasis)
                .frame(maxWidth: .infinity, minHeight: height)
                .background(DSColor.fill, in: RoundedRectangle(cornerRadius: DSRadius.button))
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    VStack {
        DSPrimaryButton(DSStrings.pause) {}
        DSPrimaryButton(DSStrings.pause, isBusy: true) {}
        DSSecondaryButton(DSStrings.loading) {}
    }
    .padding(DSSpacing.l)
}
