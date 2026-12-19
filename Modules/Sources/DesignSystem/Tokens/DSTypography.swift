import SwiftUI

/// Text styles from the design file's type scale. Built on Apple's Dynamic
/// Type styles, so text grows with the user's font size setting.
public enum DSTextStyle {
    /// The game's title on Home. 88pt.
    case hero
    /// The finish time on Results. 56pt.
    case score
    /// A screen headline. 34pt.
    case display
    /// A card or result headline. 28pt.
    case heading
    /// A course name in a row, a section title. 20pt.
    case subtitle
    case body
    case bodyEmphasis
    case subheadline
    /// A short label that needs more weight, such as a theme name. Medium.
    case subheadlineMedium
    /// The same, when chosen. Bold.
    case subheadlineEmphasis
    case footnote
    case caption

    var color: Color {
        switch self {
        case .hero, .score, .display, .heading, .subtitle, .body, .bodyEmphasis: DSColor.label
        case .subheadline, .subheadlineMedium, .subheadlineEmphasis, .footnote, .caption: DSColor.textSecondary
        }
    }

    /// Tracking in em, as in the design file.
    var tracking: CGFloat {
        switch self {
        case .hero, .score, .display: -0.02
        default: 0
        }
    }

    var weight: Font.Weight {
        switch self {
        case .hero, .score: .heavy
        case .display, .heading, .bodyEmphasis, .subheadlineEmphasis: .bold
        case .subheadlineMedium: .medium
        case .subtitle: .semibold
        case .body, .subheadline, .footnote, .caption: .regular
        }
    }

    /// The size at the default text setting.
    var size: CGFloat {
        switch self {
        case .hero: 88
        case .score: 56
        case .display: 34
        case .heading: 28
        case .subtitle: 20
        case .body, .bodyEmphasis: 17
        case .subheadline, .subheadlineMedium, .subheadlineEmphasis: 15
        case .footnote: 13
        case .caption: 12
        }
    }

    var relativeTo: Font.TextStyle {
        switch self {
        case .hero, .score, .display: .largeTitle
        case .heading: .title
        case .subtitle: .title3
        case .body, .bodyEmphasis: .body
        case .subheadline, .subheadlineMedium, .subheadlineEmphasis: .subheadline
        case .footnote: .footnote
        case .caption: .caption
        }
    }
}

private struct DSTextStyleModifier: ViewModifier {
    let style: DSTextStyle
    let color: Color?
    @ScaledMetric private var size: CGFloat

    init(style: DSTextStyle, color: Color?) {
        self.style = style
        self.color = color
        _size = ScaledMetric(wrappedValue: style.size, relativeTo: style.relativeTo)
    }

    func body(content: Content) -> some View {
        content
            .font(.system(size: size, weight: style.weight))
            .tracking(size * style.tracking)
            .foregroundStyle(color ?? style.color)
    }
}

extension View {
    /// Applies a design-system text style (font, weight, tracking and colour).
    public func dsTextStyle(_ style: DSTextStyle) -> some View {
        modifier(DSTextStyleModifier(style: style, color: nil))
    }

    /// The same, in a colour that isn't the style's own, such as on a fill.
    func dsTextStyle(_ style: DSTextStyle, color: Color) -> some View {
        modifier(DSTextStyleModifier(style: style, color: color))
    }
}
