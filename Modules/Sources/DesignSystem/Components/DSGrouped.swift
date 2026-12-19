import SwiftUI

/// A screen of grouped settings: a tinted background with white cards on it.
public struct DSGroupedScreen<Content: View>: View {
    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DSSpacing.l) {
                content
            }
            .padding(DSSpacing.m)
            .frame(maxWidth: DSSize.contentMaxWidth)
            .frame(maxWidth: .infinity)
        }
        .background(DSColor.backgroundGrouped.ignoresSafeArea())
    }
}

/// A titled card of rows, with an optional note under it. Thin lines divide the rows.
public struct DSSection<Content: View>: View {
    private let header: LocalizedStringResource?
    private let footer: LocalizedStringResource?
    private let content: Content

    public init(
        header: LocalizedStringResource? = nil,
        footer: LocalizedStringResource? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.header = header
        self.footer = footer
        self.content = content()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.xs) {
            if let header {
                Text(header)
                    .dsTextStyle(.footnote)
                    .textCase(.uppercase)
                    .tracking(DSTextStyle.footnote.size * 0.04)
                    .padding(.horizontal, DSSpacing.m)
                    .accessibilityAddTraits(.isHeader)
            }
            VStack(alignment: .leading, spacing: DSSpacing.none) {
                Group(subviews: content) { rows in
                    ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                        row
                        if index < rows.count - 1 {
                            Divider().overlay(DSColor.separator).padding(.leading, DSSpacing.m)
                        }
                    }
                }
            }
            .background(DSColor.card, in: RoundedRectangle(cornerRadius: DSRadius.tile))
            if let footer {
                Text(footer)
                    .dsTextStyle(.footnote)
                    .padding(.horizontal, DSSpacing.m)
            }
        }
    }
}

/// A row with a title and a switch.
public struct DSToggleRow: View {
    private let title: LocalizedStringResource
    @Binding private var isOn: Bool
    @ScaledMetric(relativeTo: .body) private var height = DSSize.row

    public init(_ title: LocalizedStringResource, isOn: Binding<Bool>) {
        self.title = title
        _isOn = isOn
    }

    public var body: some View {
        Toggle(isOn: $isOn) {
            Text(title).dsTextStyle(.body)
        }
        .tint(DSColor.accent)
        .padding(.horizontal, DSSpacing.m)
        .frame(minHeight: height)
    }
}

/// A row that opens another screen and shows the current choice. Use it as the
/// label of a `NavigationLink`.
public struct DSValueRow: View {
    private let title: LocalizedStringResource
    private let value: LocalizedStringResource?
    @ScaledMetric(relativeTo: .body) private var height = DSSize.row

    public init(_ title: LocalizedStringResource, value: LocalizedStringResource? = nil) {
        self.title = title
        self.value = value
    }

    public var body: some View {
        HStack(spacing: DSSpacing.xs) {
            Text(title).dsTextStyle(.body)
            Spacer(minLength: DSSpacing.s)
            if let value { Text(value).dsTextStyle(.body, color: DSColor.textSecondary) }
            Image(systemName: DSIcon.chevron.rawValue)
                .dsTextStyle(.footnote)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, DSSpacing.m)
        .frame(minHeight: height)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// A choice with a name and a line explaining it, ticked when chosen.
public struct DSOptionRow: View {
    private let title: LocalizedStringResource
    private let detail: LocalizedStringResource
    private let isSelected: Bool
    private let action: () -> Void

    public init(_ title: LocalizedStringResource, detail: LocalizedStringResource, isSelected: Bool, action: @escaping () -> Void) {
        self.title = title
        self.detail = detail
        self.isSelected = isSelected
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: DSSpacing.s) {
                VStack(alignment: .leading, spacing: DSSpacing.xxs) {
                    Text(title).dsTextStyle(.bodyEmphasis)
                    Text(detail).dsTextStyle(.footnote)
                }
                Spacer(minLength: DSSpacing.s)
                if isSelected {
                    Image(systemName: DSIcon.check.rawValue)
                        .dsTextStyle(.bodyEmphasis, color: DSColor.accent)
                        .accessibilityHidden(true)
                }
            }
            .padding(DSSpacing.m)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

extension View {
    /// For a `NavigationLink` whose label is a settings row: keeps the row's own
    /// look instead of the default blue link style.
    public func dsRowLinkStyle() -> some View {
        buttonStyle(.plain)
    }
}
