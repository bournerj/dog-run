import RealityKit
import SwiftUI

/// The 3D world: Biscuit on the lane, the obstacles ahead, the finish line.
/// Drawn from a `DSRunSceneModel`, so it is the same on Home, Run and Results.
/// It is decoration; the HUD and the prompts carry everything a player needs,
/// so VoiceOver skips it.
public struct DSRunScene: View {
    private let model: DSRunSceneModel
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dsDogOutfit) private var outfit
    @State private var holder = RigHolder()

    public init(_ model: DSRunSceneModel) {
        self.model = model
    }

    /// Rebuild the world when the look changes or a different course starts.
    private var identity: String {
        "\(scheme == .dark)-\(outfit)-\(model.obstacles.map { "\($0.kind)\(Int($0.position))" }.joined())"
    }

    public var body: some View {
        RealityView { content in
            let colors = SceneColors(scheme: scheme, outfit: outfit)
            content.camera = .virtual
            let rig = SceneRig(colors: colors, model: model, gear: outfit.gear)
            holder.rig = rig
            content.add(rig.root)
        } update: { _ in
            holder.rig?.apply(model)
        }
        .id(identity)
        .accessibilityHidden(true)
    }

    @MainActor
    private final class RigHolder {
        var rig: SceneRig?
    }
}
