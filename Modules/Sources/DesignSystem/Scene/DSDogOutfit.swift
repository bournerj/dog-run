import SwiftUI

/// What Biscuit wears: the collar, the fur colour and a piece of gear.
public struct DSDogOutfit: Equatable, Sendable {
    public enum Collar: CaseIterable, Sendable {
        case hibiscus, mango, lagoon

        /// The colour of the collar, and of its swatch in the shop.
        public var color: Color {
            switch self {
            case .hibiscus: DSColor.dogCollar
            case .mango: DSColor.boost
            case .lagoon: DSColor.slow
            }
        }
    }

    public enum Fur: CaseIterable, Sendable {
        case golden, cocoa, cream

        public var color: Color {
            switch self {
            case .golden: DSColor.dogFur
            case .cocoa: DSColor.dogFurCocoa
            case .cream: DSColor.dogFurCream
            }
        }

        var shade: Color {
            switch self {
            case .golden: DSColor.dogFurShade
            case .cocoa: DSColor.dogFurShadeCocoa
            case .cream: DSColor.dogFurShadeCream
            }
        }

        var ear: Color {
            switch self {
            case .golden: DSColor.dogEar
            case .cocoa: DSColor.dogEarCocoa
            case .cream: DSColor.dogEarCream
            }
        }
    }

    public enum Gear: CaseIterable, Sendable {
        case none, shades, cap
    }

    public var collar: Collar
    public var fur: Fur
    public var gear: Gear

    public init(collar: Collar = .hibiscus, fur: Fur = .golden, gear: Gear = .none) {
        self.collar = collar
        self.fur = fur
        self.gear = gear
    }

    public static let standard = DSDogOutfit()
}

private struct DogOutfitKey: EnvironmentKey {
    static let defaultValue = DSDogOutfit.standard
}

public extension EnvironmentValues {
    /// What Biscuit wears in every 3D scene below this view.
    var dsDogOutfit: DSDogOutfit {
        get { self[DogOutfitKey.self] }
        set { self[DogOutfitKey.self] = newValue }
    }
}
