import SwiftUI

/// One course in the list: its number, name, best time and stars, or a
/// padlock and what opens it.
public struct DSCourseRow: View {
    public enum State {
        case open(stars: Int)
        case locked
    }

    private let number: Int
    private let name: LocalizedStringResource
    private let detail: LocalizedStringResource
    private let state: State
    private let isSelected: Bool
    private let selectedLabel: LocalizedStringResource
    private let action: () -> Void
    @ScaledMetric(relativeTo: .body) private var badge = DSSize.courseBadge

    public init(
        number: Int,
        name: LocalizedStringResource,
        detail: LocalizedStringResource,
        state: State,
        isSelected: Bool,
        selectedLabel: LocalizedStringResource,
        action: @escaping () -> Void
    ) {
        self.number = number
        self.name = name
        self.detail = detail
        self.state = state
        self.isSelected = isSelected
        self.selectedLabel = selectedLabel
        self.action = action
    }

    private var isLocked: Bool {
        if case .locked = state { true } else { false }
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: DSSpacing.m) {
                badgeView
                VStack(alignment: .leading, spacing: DSSpacing.xxs) {
                    Text(name).dsTextStyle(isLocked ? .bodyEmphasis : .bodyEmphasis, color: isLocked ? DSColor.textSecondary : DSColor.label)
                    Text(detail).dsTextStyle(.footnote)
                }
                Spacer(minLength: DSSpacing.xs)
                if case .open(let stars) = state {
                    DSStars(earned: stars)
                }
            }
            .padding(DSSpacing.m)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(DSColor.backgroundGrouped, in: RoundedRectangle(cornerRadius: DSRadius.tile))
            .overlay {
                if isSelected {
                    RoundedRectangle(cornerRadius: DSRadius.tile).strokeBorder(DSColor.label, lineWidth: 2)
                }
            }
        }
        .buttonStyle(.plain)
        .disabled(isLocked)
        .accessibilityElement(children: .combine)
        .modifier(SelectedValue(isSelected: isSelected, label: selectedLabel))
    }

    private var badgeView: some View {
        ZStack {
            Circle().fill(isLocked ? DSColor.fill : DSColor.boost)
            if isLocked {
                Image(systemName: DSIcon.lock.rawValue)
                    .dsTextStyle(.bodyEmphasis, color: DSColor.textSecondary)
                    .accessibilityLabel(Text(DSStrings.locked))
            } else {
                Text(number, format: .number).dsTextStyle(.bodyEmphasis, color: DSColor.onBoost)
            }
        }
        .frame(width: badge, height: badge)
    }
}

/// Says "Selected" to VoiceOver on the chosen row, and nothing on the others.
private struct SelectedValue: ViewModifier {
    let isSelected: Bool
    let label: LocalizedStringResource

    func body(content: Content) -> some View {
        if isSelected {
            content.accessibilityValue(Text(label)).accessibilityAddTraits(.isSelected)
        } else {
            content
        }
    }
}
