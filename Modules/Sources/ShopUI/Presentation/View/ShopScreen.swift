import DesignSystem
import RewardsComponent
import SwiftUI

struct ShopScreen: View {
    @State var viewModel: any ShopViewModel
    let onClose: () -> Void

    var body: some View {
        let state = viewModel.state
        DSShopScreen(
            title: ShopStrings.title,
            backLabel: ShopStrings.close,
            bones: state.bones,
            onBack: onClose
        ) {
            DSDogPreview(outfit: state.trying.designSystem)
            ForEach(ShopCategory.allCases, id: \.self) { category in
                row(category, state)
            }
        } panel: {
            if state.action != .none {
                DSBottomPanel { actionButton(state.action) }
            }
        }
        .task { viewModel.load() }
    }

    private func row(_ category: ShopCategory, _ state: ShopScreenState) -> some View {
        DSShopRow(title: ShopStrings.heading(category)) {
            ForEach(ShopItemID.allCases.filter { $0.category == category }, id: \.self) { item in
                let isOwned = state.owned.contains(item)
                DSShopTile(
                    label: ShopStrings.label(item, isOwned: isOwned),
                    spoken: ShopStrings.spoken(item, isOwned: isOwned),
                    isSelected: state.trying[category] == item,
                    action: { viewModel.select(item) }
                ) {
                    glyph(item)
                }
            }
        }
    }

    @ViewBuilder
    private func glyph(_ item: ShopItemID) -> some View {
        let outfit = Outfit(collar: item, fur: item, gear: item).designSystem
        switch item.category {
        case .collar: DSSwatch(outfit.collar.color)
        case .fur: DSSwatch(outfit.fur.color)
        case .gear: DSGearGlyph(outfit.gear)
        }
    }

    @ViewBuilder
    private func actionButton(_ action: ShopScreenState.Action) -> some View {
        switch action {
        case .buy(let item):
            DSPrimaryButton(ShopStrings.buy(String(localized: ShopStrings.name(item)), item.price), action: viewModel.buy)
        case .needMore(_, let missing):
            DSPrimaryButton(ShopStrings.needMore(missing), action: {}).disabled(true)
        case .none:
            EmptyView()
        }
    }
}
