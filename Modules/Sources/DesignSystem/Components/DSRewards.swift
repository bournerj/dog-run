import SwiftUI

/// The player's bones in a gold pill, such as "320 bones".
public struct DSBonesPill: View {
    private let count: Int

    public init(count: Int) {
        self.count = count
    }

    public var body: some View {
        Text(DSStrings.bones(count))
            .dsTextStyle(.bodyEmphasis, color: DSColor.onBoost)
            .padding(.horizontal, DSSpacing.s)
            .padding(.vertical, DSSpacing.xs)
            .background(DSColor.boost, in: Capsule())
    }
}

/// One achievement: its name, how far along it is, what it asks and a bar.
/// Finished ones show the accent colour; the others a gold or blue bar.
public struct DSAchievementCard: View {
    public enum Tint {
        case gold, blue
    }

    private let title: LocalizedStringResource
    private let status: LocalizedStringResource
    private let detail: LocalizedStringResource
    private let fraction: Double
    private let isDone: Bool
    private let tint: Tint
    @ScaledMetric(relativeTo: .body) private var barHeight = DSSize.achievementBar

    public init(
        title: LocalizedStringResource,
        status: LocalizedStringResource,
        detail: LocalizedStringResource,
        fraction: Double,
        isDone: Bool,
        tint: Tint
    ) {
        self.title = title
        self.status = status
        self.detail = detail
        self.fraction = fraction
        self.isDone = isDone
        self.tint = tint
    }

    private var barColor: Color {
        if isDone { return DSColor.accent }
        return tint == .gold ? DSColor.boost : DSColor.slow
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.xs) {
            HStack(alignment: .firstTextBaseline, spacing: DSSpacing.xs) {
                Text(title).dsTextStyle(.bodyEmphasis)
                Spacer(minLength: DSSpacing.xs)
                Text(status).dsTextStyle(.footnote).multilineTextAlignment(.trailing)
            }
            Text(detail).dsTextStyle(.footnote)
            Capsule()
                .fill(DSColor.fill)
                .frame(height: barHeight)
                .overlay(alignment: .leading) {
                    GeometryReader { proxy in
                        Capsule().fill(barColor).frame(width: proxy.size.width * min(1, max(0, fraction)))
                    }
                }
        }
        .padding(DSSpacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(DSColor.card, in: RoundedRectangle(cornerRadius: DSRadius.tile))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(title))
        .accessibilityValue(Text(status))
        .accessibilityHint(Text(detail))
    }
}

/// A coloured dot, for choosing a collar or fur colour.
public struct DSSwatch: View {
    private let color: Color
    @ScaledMetric(relativeTo: .body) private var size = DSSize.shopGlyph

    public init(_ color: Color) {
        self.color = color
    }

    public var body: some View {
        Circle().fill(color).frame(width: size, height: size)
    }
}

/// A small drawing of a piece of gear, for its shop tile.
public struct DSGearGlyph: View {
    private let gear: DSDogOutfit.Gear
    @ScaledMetric(relativeTo: .body) private var size = DSSize.shopGlyph

    public init(_ gear: DSDogOutfit.Gear) {
        self.gear = gear
    }

    public var body: some View {
        Group {
            switch gear {
            case .none:
                Image(systemName: DSIcon.none.rawValue)
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(DSColor.textSecondary)
            case .shades:
                HStack(spacing: size * 0.05) {
                    RoundedRectangle(cornerRadius: size * 0.12).fill(DSColor.dogInk)
                    RoundedRectangle(cornerRadius: size * 0.12).fill(DSColor.dogInk)
                }
                .frame(height: size * 0.36)
            case .cap:
                VStack(spacing: DSSpacing.none) {
                    UnevenRoundedRectangle(topLeadingRadius: size * 0.5, topTrailingRadius: size * 0.5)
                        .fill(DSColor.slow)
                        .frame(height: size * 0.5)
                    Capsule().fill(DSColor.slow).frame(width: size, height: size * 0.12)
                }
            }
        }
        .frame(width: size, height: size)
    }
}

/// One choice in the shop: a drawing above a label, outlined when it is the one
/// Biscuit is wearing or trying on.
public struct DSShopTile<Glyph: View>: View {
    private let label: LocalizedStringResource
    private let spoken: LocalizedStringResource
    private let isSelected: Bool
    private let glyph: Glyph
    private let action: () -> Void
    @ScaledMetric(relativeTo: .body) private var minSize = DSSize.shopTile

    public init(
        label: LocalizedStringResource,
        spoken: LocalizedStringResource,
        isSelected: Bool,
        action: @escaping () -> Void,
        @ViewBuilder glyph: () -> Glyph
    ) {
        self.label = label
        self.spoken = spoken
        self.isSelected = isSelected
        self.action = action
        self.glyph = glyph()
    }

    public var body: some View {
        Button(action: action) {
            VStack(spacing: DSSpacing.xs) {
                glyph
                Text(label).dsTextStyle(.footnote, color: DSColor.label).multilineTextAlignment(.center)
            }
            .padding(DSSpacing.xs)
            .frame(minWidth: minSize, minHeight: minSize)
            .background(DSColor.card, in: RoundedRectangle(cornerRadius: DSRadius.tile))
            .overlay {
                RoundedRectangle(cornerRadius: DSRadius.tile)
                    .strokeBorder(
                        isSelected ? DSColor.label : DSColor.separator,
                        lineWidth: isSelected ? DSSize.ring : DSSize.hairline
                    )
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(spoken))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// A row of shop tiles under a heading, such as Collar.
public struct DSShopRow<Tiles: View>: View {
    private let title: LocalizedStringResource
    private let tiles: Tiles

    public init(title: LocalizedStringResource, @ViewBuilder tiles: () -> Tiles) {
        self.title = title
        self.tiles = tiles()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.xs) {
            Text(title).dsTextStyle(.bodyEmphasis).accessibilityAddTraits(.isHeader)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: DSSpacing.s) { tiles }
                    .padding(DSSize.ring)
            }
            .scrollClipDisabled()
        }
    }
}

/// Biscuit in 3D on a card, wearing whatever is being tried on.
public struct DSDogPreview: View {
    private let outfit: DSDogOutfit
    @ScaledMetric(relativeTo: .body) private var height = DSSize.dogPreview

    public init(outfit: DSDogOutfit) {
        self.outfit = outfit
    }

    public var body: some View {
        DSRunScene(DSRunSceneModel(cameraAngle: 1.1, zoom: 1.7))
            .environment(\.dsDogOutfit, outfit)
            .frame(height: height)
            .clipShape(RoundedRectangle(cornerRadius: DSRadius.card))
    }
}

/// The Shop's layout: a title bar with a back button and the bones pill, a
/// scrolling body, and a panel at the bottom that only appears when there is
/// something to buy.
public struct DSShopScreen<Body: View, Panel: View>: View {
    private let title: LocalizedStringResource
    private let backLabel: LocalizedStringResource
    private let bones: Int
    private let onBack: () -> Void
    private let content: Body
    private let panel: Panel

    public init(
        title: LocalizedStringResource,
        backLabel: LocalizedStringResource,
        bones: Int,
        onBack: @escaping () -> Void,
        @ViewBuilder content: () -> Body,
        @ViewBuilder panel: () -> Panel
    ) {
        self.title = title
        self.backLabel = backLabel
        self.bones = bones
        self.onBack = onBack
        self.content = content()
        self.panel = panel()
    }

    public var body: some View {
        VStack(spacing: DSSpacing.none) {
            HStack(spacing: DSSpacing.s) {
                DSIconButton(.back, label: backLabel, action: onBack)
                Text(title).dsTextStyle(.display).accessibilityAddTraits(.isHeader)
                Spacer()
                DSBonesPill(count: bones)
            }
            .padding(DSSpacing.m)
            .frame(maxWidth: DSSize.contentMaxWidth)
            .frame(maxWidth: .infinity)
            ScrollView {
                VStack(alignment: .leading, spacing: DSSpacing.m) { content }
                    .padding(DSSpacing.m)
                    .frame(maxWidth: DSSize.contentMaxWidth)
                    .frame(maxWidth: .infinity)
            }
            panel
        }
        .background(DSColor.background.ignoresSafeArea())
    }
}
