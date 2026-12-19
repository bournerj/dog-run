import SwiftUI

/// Semantic colours, from the design file's tokens. Each has a light and a dark
/// value in `Resources/Colors.xcassets`, so screens never pick between them.
/// Screens refer to the role ("secondary text"), never to a concrete colour.
public enum DSColor {
    // MARK: Interface

    public static let background = Color("Background", bundle: .module)
    public static let backgroundGrouped = Color("BackgroundGrouped", bundle: .module)
    public static let card = Color("Card", bundle: .module)
    public static let label = Color("Label", bundle: .module)
    public static let textSecondary = Color("TextSecondary", bundle: .module)
    public static let separator = Color("Separator", bundle: .module)
    /// A soft wash behind a control, such as a secondary button.
    public static let fill = Color("Fill", bundle: .module)
    public static let accent = Color("Accent", bundle: .module)
    public static let onAccent = Color("OnAccent", bundle: .module)
    public static let destructive = Color("Destructive", bundle: .module)
    /// A faint outline around a small preview picture.
    public static let shadowSoft = Color("ShadowSoft", bundle: .module)
    /// The dark wash behind a pause card or alert.
    public static let dimming = Color("Dimming", bundle: .module)

    // MARK: Gameplay meaning

    /// Speed-ups are warm gold. Never the only sign: each is also worded.
    public static let boost = Color("Boost", bundle: .module)
    /// Text on a boost fill: ink in both looks.
    public static let onBoost = Color("OnBoost", bundle: .module)
    /// Slow-downs are cool blue.
    public static let slow = Color("Slow", bundle: .module)
    public static let onSlow = Color("OnSlow", bundle: .module)

    // MARK: Scene (the 3D world)

    static let sky = Color("Sky", bundle: .module)
    static let skyCloud = Color("SkyCloud", bundle: .module)
    static let track = Color("Track", bundle: .module)
    static let trackLane = Color("TrackLane", bundle: .module)
    static let dogFur = Color("DogFur", bundle: .module)
    static let dogFurShade = Color("DogFurShade", bundle: .module)
    static let dogEar = Color("DogEar", bundle: .module)
    static let dogSnout = Color("DogSnout", bundle: .module)
    static let dogInk = Color("DogInk", bundle: .module)
    static let dogCollar = Color("DogCollar", bundle: .module)
    static let dogFurCocoa = Color("DogFurCocoa", bundle: .module)
    static let dogFurShadeCocoa = Color("DogFurShadeCocoa", bundle: .module)
    static let dogEarCocoa = Color("DogEarCocoa", bundle: .module)
    static let dogFurCream = Color("DogFurCream", bundle: .module)
    static let dogFurShadeCream = Color("DogFurShadeCream", bundle: .module)
    static let dogEarCream = Color("DogEarCream", bundle: .module)
    static let turtle = Color("Turtle", bundle: .module)
    static let turtleShell = Color("TurtleShell", bundle: .module)
    static let sloth = Color("Sloth", bundle: .module)
    static let snail = Color("Snail", bundle: .module)
    static let snailShell = Color("SnailShell", bundle: .module)
    static let cheetah = Color("Cheetah", bundle: .module)
    static let treadmill = Color("Treadmill", bundle: .module)
    static let food = Color("Food", bundle: .module)
    static let finishDark = Color("FinishDark", bundle: .module)
    static let finishLight = Color("FinishLight", bundle: .module)
}
