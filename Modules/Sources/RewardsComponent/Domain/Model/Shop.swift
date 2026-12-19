public enum ShopCategory: String, CaseIterable, Sendable, Codable {
    case collar
    case fur
    case gear
}

/// Everything that can be put on Biscuit.
public enum ShopItemID: String, CaseIterable, Sendable, Codable {
    case hibiscus, mango, lagoon
    case golden, cocoa, cream
    case noGear, shades, cap

    public var category: ShopCategory {
        switch self {
        case .hibiscus, .mango, .lagoon: .collar
        case .golden, .cocoa, .cream: .fur
        case .noGear, .shades, .cap: .gear
        }
    }

    /// Bones to buy it. Zero means it comes with Biscuit.
    public var price: Int {
        switch self {
        case .hibiscus, .golden, .noGear: 0
        case .mango: 40
        case .cocoa: 60
        case .lagoon: 80
        case .cream: 120
        case .shades: 150
        case .cap: 200
        }
    }

    /// What Biscuit wears before anything is chosen.
    public static func standard(for category: ShopCategory) -> ShopItemID {
        switch category {
        case .collar: .hibiscus
        case .fur: .golden
        case .gear: .noGear
        }
    }
}

/// What Biscuit is wearing.
public struct Outfit: Sendable, Equatable {
    public var collar: ShopItemID
    public var fur: ShopItemID
    public var gear: ShopItemID

    public init(collar: ShopItemID = .hibiscus, fur: ShopItemID = .golden, gear: ShopItemID = .noGear) {
        self.collar = collar
        self.fur = fur
        self.gear = gear
    }

    public subscript(category: ShopCategory) -> ShopItemID {
        get {
            switch category {
            case .collar: collar
            case .fur: fur
            case .gear: gear
            }
        }
        set {
            switch category {
            case .collar: collar = newValue
            case .fur: fur = newValue
            case .gear: gear = newValue
            }
        }
    }
}

/// The shop as the player sees it: bones, what they own, what they wear.
public struct ShopState: Sendable, Equatable {
    public let bones: Int
    public let owned: Set<ShopItemID>
    public let outfit: Outfit

    public init(bones: Int, owned: Set<ShopItemID>, outfit: Outfit) {
        self.bones = bones
        self.owned = owned
        self.outfit = outfit
    }
}

public enum BuyResult: Sendable, Equatable {
    case bought
    case alreadyOwned
    case notEnoughBones
}
