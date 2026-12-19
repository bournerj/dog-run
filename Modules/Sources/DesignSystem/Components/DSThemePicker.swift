import SwiftUI

/// Which look a theme option previews.
public enum DSThemeLook: Sendable {
    case system, light, dark
}

/// One option in a `DSThemePicker`.
public struct DSThemeChoice<ID: Hashable>: Identifiable {
    public let id: ID
    public let look: DSThemeLook
    public let name: LocalizedStringResource

    public init(id: ID, look: DSThemeLook, name: LocalizedStringResource) {
        self.id = id
        self.look = look
        self.name = name
    }
}

/// Side-by-side tiles for choosing the theme, each a mini picture of the run
/// scene in that look. It fills a whole card, so use it on its own in a `DSSection`.
public struct DSThemePicker<ID: Hashable>: View {
    private let title: LocalizedStringResource
    private let choices: [DSThemeChoice<ID>]
    private let selected: ID
    private let onSelect: (ID) -> Void

    public init(
        _ title: LocalizedStringResource,
        choices: [DSThemeChoice<ID>],
        selected: ID,
        onSelect: @escaping (ID) -> Void
    ) {
        self.title = title
        self.choices = choices
        self.selected = selected
        self.onSelect = onSelect
    }

    public var body: some View {
        HStack(spacing: DSSpacing.xs) {
            ForEach(choices) { choice in
                DSThemeOptionTile(
                    look: choice.look,
                    name: choice.name,
                    isSelected: choice.id == selected
                ) {
                    onSelect(choice.id)
                }
            }
        }
        .padding(DSSpacing.m)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text(title))
    }
}

struct DSThemeOptionTile: View {
    let look: DSThemeLook
    let name: LocalizedStringResource
    let isSelected: Bool
    let action: () -> Void
    @ScaledMetric(relativeTo: .body) private var previewHeight = DSSize.themePreview
    @ScaledMetric(relativeTo: .body) private var badgeSize = DSSize.iconSmall

    private var outline: CGFloat { isSelected ? DSSize.ring : DSSize.hairline }

    var body: some View {
        Button(action: action) {
            VStack(spacing: DSSpacing.xs) {
                preview
                    .frame(height: previewHeight)
                    .clipShape(RoundedRectangle(cornerRadius: DSRadius.small))
                    .overlay {
                        RoundedRectangle(cornerRadius: DSRadius.small)
                            .strokeBorder(DSColor.shadowSoft, lineWidth: DSSize.hairline)
                    }
                    .overlay(alignment: .topTrailing) {
                        if isSelected { badge.padding(DSSpacing.xxs) }
                    }
                Text(name)
                    .dsTextStyle(isSelected ? .subheadlineEmphasis : .subheadlineMedium, color: DSColor.label)
                    .padding(.bottom, DSSpacing.xxs)
            }
            .padding(DSSpacing.xs - outline)
            .frame(maxWidth: .infinity)
            .overlay {
                RoundedRectangle(cornerRadius: DSRadius.tile)
                    .strokeBorder(isSelected ? DSColor.label : DSColor.separator, lineWidth: outline)
            }
            .contentShape(RoundedRectangle(cornerRadius: DSRadius.tile))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(name))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var badge: some View {
        Image(systemName: DSIcon.check.rawValue)
            .dsTextStyle(.caption, color: DSColor.onAccent)
            .frame(width: badgeSize, height: badgeSize)
            .background(DSColor.accent, in: Circle())
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var preview: some View {
        switch look {
        case .light:
            DSThemeScene().environment(\.colorScheme, .light)
        case .dark:
            DSThemeScene().environment(\.colorScheme, .dark)
        case .system:
            DSThemeScene()
                .environment(\.colorScheme, .light)
                .overlay {
                    DSThemeScene()
                        .environment(\.colorScheme, .dark)
                        .mask {
                            HStack(spacing: DSSpacing.none) {
                                Color.clear
                                Color.black
                            }
                        }
                }
        }
    }
}

/// A tiny run scene: sky, a cloud, a boost and a stretch of track.
private struct DSThemeScene: View {
    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            ZStack(alignment: .topLeading) {
                DSColor.sky
                Capsule().fill(DSColor.skyCloud)
                    .frame(width: w * 0.34, height: h * 0.20)
                    .offset(x: w * 0.10, y: h * 0.14)
                Capsule().fill(DSColor.boost)
                    .frame(width: w * 0.30, height: h * 0.13)
                    .offset(x: w * 0.58, y: h * 0.52)
                Capsule().fill(DSColor.track)
                    .frame(width: w * 0.36, height: h * 0.13)
                    .offset(x: w * 0.22, y: h * 0.73)
            }
        }
    }
}
