/// Every icon the app uses. All are SF Symbols, Apple's built-in icon set.
public enum DSIcon: String {
    case pause = "pause.fill"
    case lock = "lock.fill"
    case star = "star.fill"
    case starEmpty = "star"
    case back = "chevron.left"
    case settings = "gearshape.fill"
    case check = "checkmark"
    case chevron = "chevron.right"
    case achievements = "trophy.fill"
    /// "Nothing", for the empty choice of a shop row.
    case none = "nosign"
    /// The arrow that marks a speed-up when colour is not enough.
    case boostArrow = "arrow.up"
    /// The arrow that marks a slow-down when colour is not enough.
    case slowArrow = "arrow.down"
}
