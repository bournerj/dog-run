import Foundation

/// Every piece of user-visible text in ShopUI, as a typed key into
/// `Resources/Localizable.xcstrings`. The English text lives only in that
/// catalog. Views refer to these constants and never write text themselves.
///
/// Key naming: `<module>.<screen or area>.<element>`, lower case, with
/// underscores between words.
enum ShopStrings {
    /// VoiceOver label for the round back button on the Shop screen. The button shows only an arrow.
    static let close = LocalizedStringResource(
        "shop.close",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "VoiceOver label for the round back button on the Shop screen. The button shows only an arrow."
    )

    /// Title of the Shop screen, where bones buy things for Biscuit.
    static let title = LocalizedStringResource(
        "shop.title",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Title of the Shop screen, where bones buy things for Biscuit."
    )

    /// Heading above the collar choices.
    static let collar = LocalizedStringResource(
        "shop.collar",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading above the collar choices."
    )

    /// Heading above the fur colour choices.
    static let fur = LocalizedStringResource(
        "shop.fur",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading above the fur colour choices."
    )

    /// Heading above the gear choices, such as sunglasses and a cap.
    static let gear = LocalizedStringResource(
        "shop.gear",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Heading above the gear choices, such as sunglasses and a cap."
    )

    /// Name of the pink-red collar Biscuit starts with.
    static let hibiscus = LocalizedStringResource(
        "shop.item.hibiscus",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the pink-red collar Biscuit starts with."
    )

    /// Name of the orange collar.
    static let mango = LocalizedStringResource(
        "shop.item.mango",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the orange collar."
    )

    /// Name of the blue collar.
    static let lagoon = LocalizedStringResource(
        "shop.item.lagoon",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the blue collar."
    )

    /// Name of the golden fur Biscuit starts with.
    static let golden = LocalizedStringResource(
        "shop.item.golden",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the golden fur Biscuit starts with."
    )

    /// Name of the dark brown fur.
    static let cocoa = LocalizedStringResource(
        "shop.item.cocoa",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the dark brown fur."
    )

    /// Name of the pale cream fur.
    static let cream = LocalizedStringResource(
        "shop.item.cream",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the pale cream fur."
    )

    /// Choice that puts no gear on Biscuit.
    static let noGear = LocalizedStringResource(
        "shop.item.none",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Choice that puts no gear on Biscuit."
    )

    /// Name of the sunglasses.
    static let shades = LocalizedStringResource(
        "shop.item.shades",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the sunglasses."
    )

    /// Name of the cap.
    static let cap = LocalizedStringResource(
        "shop.item.cap",
        bundle: .atURL(Bundle.module.bundleURL),
        comment: "Name of the cap."
    )

    /// Label under a shop item that is not owned yet. %1$@ is its name, %2$lld its price in bones. The dot is a separator.
    static func priced(_ name: String, _ price: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "shop.tile.priced",
            defaultValue: "\(name) \(price)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Label under a shop item that is not owned yet. %1$@ is its name, %2$lld its price in bones. The dot is a separator."
        )
    }

    /// Spoken by VoiceOver for a shop item that is not owned yet. %1$@ is its name, %2$lld its price in bones.
    static func pricedSpoken(_ name: String, _ price: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "shop.tile.priced_spoken",
            defaultValue: "\(name) \(price)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Spoken by VoiceOver for a shop item that is not owned yet. %1$@ is its name, %2$lld its price in bones."
        )
    }

    /// Main button in the shop. %1$@ is the name of the item being tried on, %2$lld its price in bones.
    static func buy(_ name: String, _ price: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "shop.buy",
            defaultValue: "\(name) \(price)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Main button in the shop. %1$@ is the name of the item being tried on, %2$lld its price in bones."
        )
    }

    /// Disabled button in the shop when the player cannot afford the item being tried on. %lld is how many more bones are needed.
    static func needMore(_ missing: Int) -> LocalizedStringResource {
        LocalizedStringResource(
            "shop.need_more",
            defaultValue: "\(missing)",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Disabled button in the shop when the player cannot afford the item being tried on. %lld is how many more bones are needed."
        )
    }
}
