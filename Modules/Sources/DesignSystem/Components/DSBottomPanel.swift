import SwiftUI

/// The plain area under a scene that holds the buttons, as on Home and the
/// course list. Reaches under the home indicator.
public struct DSBottomPanel<Content: View>: View {
    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        VStack(spacing: DSSpacing.s) { content }
            .padding(DSSpacing.m)
            .frame(maxWidth: DSSize.contentMaxWidth)
            .frame(maxWidth: .infinity)
            .background(DSColor.background.ignoresSafeArea(edges: .bottom))
    }
}

/// A scene with a title over its sky and a panel below, like Home.
public struct DSSceneScreen<Title: View, Panel: View>: View {
    private let model: DSRunSceneModel
    private let title: Title
    private let panel: Panel

    public init(scene: DSRunSceneModel, @ViewBuilder title: () -> Title, @ViewBuilder panel: () -> Panel) {
        self.model = scene
        self.title = title()
        self.panel = panel()
    }

    public var body: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .top) {
                DSRunScene(model).ignoresSafeArea(edges: .top)
                title.padding(.top, DSSpacing.xl)
            }
            DSBottomPanel { panel }
        }
    }
}

/// The large heading and its line under it, centred, such as "Dog Run".
public struct DSTitleBlock: View {
    private let title: LocalizedStringResource
    private let subtitle: LocalizedStringResource

    public init(title: LocalizedStringResource, subtitle: LocalizedStringResource) {
        self.title = title
        self.subtitle = subtitle
    }

    public var body: some View {
        VStack(spacing: DSSpacing.xs) {
            Text(title).dsTextStyle(.hero).minimumScaleFactor(0.5).lineLimit(1).accessibilityAddTraits(.isHeader)
            Text(subtitle).dsTextStyle(.bodyEmphasis).multilineTextAlignment(.center)
        }
        .padding(.horizontal, DSSpacing.m)
    }
}
