import DesignSystem
import Foundation
import RewardsComponent

extension ShopStrings {
    static func name(_ item: ShopItemID) -> LocalizedStringResource {
        switch item {
        case .hibiscus: hibiscus
        case .mango: mango
        case .lagoon: lagoon
        case .golden: golden
        case .cocoa: cocoa
        case .cream: cream
        case .noGear: noGear
        case .shades: shades
        case .cap: cap
        }
    }

    static func heading(_ category: ShopCategory) -> LocalizedStringResource {
        switch category {
        case .collar: collar
        case .fur: fur
        case .gear: gear
        }
    }

    /// The label under a tile: the price only while it is not owned.
    static func label(_ item: ShopItemID, isOwned: Bool) -> LocalizedStringResource {
        isOwned ? name(item) : priced(String(localized: name(item)), item.price)
    }

    static func spoken(_ item: ShopItemID, isOwned: Bool) -> LocalizedStringResource {
        isOwned ? name(item) : pricedSpoken(String(localized: name(item)), item.price)
    }
}

public extension Outfit {
    /// The same outfit in the design system's own terms.
    var designSystem: DSDogOutfit {
        let collar: DSDogOutfit.Collar = switch self.collar {
        case .mango: .mango
        case .lagoon: .lagoon
        default: .hibiscus
        }
        let fur: DSDogOutfit.Fur = switch self.fur {
        case .cocoa: .cocoa
        case .cream: .cream
        default: .golden
        }
        let gear: DSDogOutfit.Gear = switch self.gear {
        case .shades: .shades
        case .cap: .cap
        default: .none
        }
        return DSDogOutfit(collar: collar, fur: fur, gear: gear)
    }
}
