import Foundation
import RealityKit
import UIKit

/// The live entities of the scene, moved each frame to match the model.
@MainActor
final class SceneRig {
    let root = Entity()
    private let dog: SceneBuilder.Dog
    private let startTreadmill: Entity
    private let gate: Entity
    private let dashes: [Entity]
    private let camera = PerspectiveCamera()
    private let obstacles: [Entity]

    private static let dashSpacing: Float = 6
    private static let visibleAhead: Float = 90

    init(colors c: SceneColors, model: DSRunSceneModel, gear: DSDogOutfit.Gear = .none) {
        // The sky: a huge flat backdrop behind the hills.
        var skyMaterial = UnlitMaterial(color: c.sky)
        skyMaterial.faceCulling = .none
        root.addChild(ModelEntity(mesh: .generateSphere(radius: 520), materials: [skyMaterial]))
        // Ground: grass, the sandy lane and hills on the horizon.
        root.addChild(SceneBuilder.box([1400, 0.2, 1400], c.grass, at: [0, -0.1, -150], corner: 0))
        root.addChild(SceneBuilder.box([7, 0.22, 400], c.lane, at: [0, -0.09, -150], corner: 0))
        for (x, z, r, h): (Float, Float, Float, Float) in [(-90, -230, 50, 0.16), (70, -240, 60, 0.14), (-10, -250, 45, 0.2), (160, -225, 45, 0.16), (-170, -225, 45, 0.16)] {
            root.addChild(SceneBuilder.part(.generateSphere(radius: r), c.grass, at: [x, 0, z], scale: [1.4, h, 0.5]))
        }
        for (x, y, z, w): (Float, Float, Float, Float) in [(-40, 55, -170, 26), (45, 70, -190, 32), (-90, 85, -200, 24)] {
            root.addChild(ModelEntity(mesh: .generateSphere(radius: 1), materials: [UnlitMaterial(color: c.cloud)]).configured(at: [x, y, z], scale: [w, w * 0.22, w * 0.3]))
        }
        // Centre dashes that slide past.
        let dashes = (0..<22).map { _ in SceneBuilder.box([0.16, 0.02, 1.6], c.cloud, corner: 0) }
        for dash in dashes { root.addChild(dash) }
        self.dashes = dashes

        let startTreadmill = SceneBuilder.makeTreadmill(c)
        root.addChild(startTreadmill)
        self.startTreadmill = startTreadmill
        let gate = SceneBuilder.makeFinishGate(c)
        gate.isEnabled = false
        root.addChild(gate)
        self.gate = gate

        var obstacles: [Entity] = []
        for obstacle in model.obstacles {
            let entity: Entity = switch obstacle.kind {
            case .snail: SceneBuilder.makeSnail(c)
            case .turtle: SceneBuilder.makeTurtle(c)
            case .sloth: SceneBuilder.makeSloth(c)
            case .food: SceneBuilder.makeFood(c, elevated: obstacle.isElevated)
            case .treadmill: SceneBuilder.marked(SceneBuilder.makeTreadmill(c, belt: 3.0), with: SceneBuilder.makeRing(c, radiusX: 1.6, radiusZ: 2.3))
            case .cheetah: SceneBuilder.marked(SceneBuilder.makeCheetah(c), with: SceneBuilder.makeRing(c, radiusX: 1.4, radiusZ: 2.0))
            }
            root.addChild(entity)
            obstacles.append(entity)
        }
        self.obstacles = obstacles

        let dog = SceneBuilder.Dog(c, gear: gear)
        root.addChild(dog.root)
        self.dog = dog

        // Light: a warm sun from above and behind the camera, and a soft fill.
        let sun = Entity()
        sun.components.set(DirectionalLightComponent(color: .white, intensity: 1900, isRealWorldProxy: false))
        sun.look(at: [0, 0, 0], from: [4, 9, 6], relativeTo: nil)
        root.addChild(sun)
        let fill = Entity()
        fill.components.set(DirectionalLightComponent(color: .white, intensity: 650, isRealWorldProxy: false))
        fill.look(at: [0, 0, 0], from: [-5, 4, -3], relativeTo: nil)
        root.addChild(fill)

        // Chase camera: behind and above the dog, looking down the lane.
        camera.camera.fieldOfViewInDegrees = 50
        camera.camera.fieldOfViewOrientation = .vertical
        camera.camera.near = 0.1
        camera.camera.far = 600
        root.addChild(camera)

        apply(model)
    }

    func apply(_ model: DSRunSceneModel) {
        let distance = Float(model.distance)

        // Dashes slide toward the camera as the dog runs.
        let offset = distance.truncatingRemainder(dividingBy: Self.dashSpacing)
        for (index, dash) in dashes.enumerated() {
            dash.position = [0, 0.03, offset - Self.dashSpacing * Float(index) + 12]
        }

        // Treadmill the dog starts on.
        let startZ = distance
        startTreadmill.isEnabled = model.showsStartTreadmill && startZ < 6
        startTreadmill.position = [0, 0, startZ]

        for (index, entity) in obstacles.enumerated() where index < model.obstacles.count {
            let obstacle = model.obstacles[index]
            let z = distance - Float(obstacle.position)
            let visible = !obstacle.isGone && z > -Self.visibleAhead && z < 8
            entity.isEnabled = visible
            guard visible else { continue }
            entity.position = [0, 0, z]
            if obstacle.kind == .food, let item = entity.findEntity(named: "item") {
                // The treat spins and bobs; its ring stays on the ground.
                item.orientation = simd_quatf(angle: distance * 0.6, axis: [0, 1, 0])
                item.position.y = (obstacle.isElevated ? 1.0 : 0) + 0.12 * sin(distance * 0.5)
            }
        }

        if let finish = model.finishPosition {
            let z = distance - Float(finish)
            gate.isEnabled = z > -Self.visibleAhead && z < 8
            gate.position = [0, 0, z]
        } else {
            gate.isEnabled = false
        }

        applyCamera(model)
        applyDog(model)
    }

    /// Chase view from behind during a run; a three-quarter view orbiting the
    /// dog on Home and Results.
    private func applyCamera(_ model: DSRunSceneModel) {
        let angle = Float(model.cameraAngle)
        if angle == 0 {
            camera.look(at: [0, 1.0, -8], from: [0, 3.3, 6.6], relativeTo: nil)
        } else {
            let radius: Float = 5.4 / Float(model.zoom)
            camera.look(at: [0, 0.75, 0], from: [radius * sin(angle), 1.7, radius * cos(angle)], relativeTo: nil)
        }
    }

    private func applyDog(_ model: DSRunSceneModel) {
        let stride = Float(model.stride)
        let riding = model.isRidingCheetah
        dog.cheetah.isEnabled = riding
        // Biscuit sits up on the cheetah and rests; otherwise he runs.
        let hopHeight = 1.1 * Float(model.height)
        let onTreadmill: Float = model.showsStartTreadmill && model.distance < 1.7 ? 0.26 : 0
        let bob: Float = model.pace > 0 ? abs(sin(stride * 2.0)) * 0.06 : 0
        dog.body.position = [0, (riding ? 0.78 : onTreadmill) + hopHeight + bob, riding ? 0.05 : 0]
        dog.body.orientation = simd_quatf(angle: model.pace > 0 ? sin(stride * 2.0) * 0.03 : 0, axis: [1, 0, 0])
        // Ducking squashes the dog toward the ground.
        dog.body.scale = [1, model.isDucking ? 0.55 : 1, 1]
        let swing: Float = riding ? 0 : min(1, Float(model.pace)) * 0.85
        for (index, leg) in dog.legs.enumerated() {
            // Diagonal pairs move together, like a trot.
            let phase = stride * 2.0 + (index == 0 || index == 3 ? 0 : .pi)
            let tuck: Float = model.height > 0.05 ? -0.6 : 0
            leg.orientation = simd_quatf(angle: sin(phase) * swing + tuck, axis: [1, 0, 0])
            leg.isEnabled = !riding
        }
        let wag: Float = sin(stride * 3.0 + 1) * 0.4
        dog.tail.orientation = simd_quatf(angle: wag, axis: [0, 0, 1]) * simd_quatf(angle: 0.35, axis: [1, 0, 0])
        if riding {
            dog.cheetah.position = [0, 0, 0]
            // Cheetah legs are fixed primitives; a bounce stands in for its gallop.
            dog.cheetah.position.y = abs(sin(stride * 2.0)) * 0.08
        }
    }
}


private extension ModelEntity {
    func configured(at position: SIMD3<Float>, scale: SIMD3<Float>) -> ModelEntity {
        self.position = position
        self.scale = scale
        return self
    }
}
