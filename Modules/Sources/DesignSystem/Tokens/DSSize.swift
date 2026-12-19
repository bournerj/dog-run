import CoreGraphics

/// Fixed sizes. Each is the size at the default text setting; components
/// scale them with `@ScaledMetric` so they grow with the user's text size.
public enum DSSize {
    public static let button: CGFloat = 54
    public static let iconButton: CGFloat = 44
    /// The numbered circle beside each step of a how-to card.
    public static let stepBadge: CGFloat = 32
    public static let row: CGFloat = 52
    /// The round number or lock beside a course.
    public static let courseBadge: CGFloat = 40
    public static let progress: CGFloat = 12
    public static let courseProgress: CGFloat = 6
    public static let star: CGFloat = 22
    public static let resultStar: CGFloat = 48
    public static let icon: CGFloat = 24
    /// The widest a card may be, so it stays a card on iPad.
    public static let cardMaxWidth: CGFloat = 480
    /// The widest content may be on iPad.
    public static let contentMaxWidth: CGFloat = 560
    /// The height of a mini scene in the theme picker.
    public static let themePreview: CGFloat = 64
    /// The tick badge on a chosen theme.
    public static let iconSmall: CGFloat = 20
    /// The outline round the chosen theme.
    public static let ring: CGFloat = 3
    public static let hairline: CGFloat = 1
    /// A shop tile's minimum width and height.
    public static let shopTile: CGFloat = 104
    /// The colour dot or gear drawing inside a shop tile.
    public static let shopGlyph: CGFloat = 40
    /// The dog preview card at the top of the shop.
    public static let dogPreview: CGFloat = 240
    /// The narrowest an achievement card gets before the grid drops to one column.
    public static let achievementCardMin: CGFloat = 240
    /// The bar showing progress towards an achievement.
    public static let achievementBar: CGFloat = 10
}
