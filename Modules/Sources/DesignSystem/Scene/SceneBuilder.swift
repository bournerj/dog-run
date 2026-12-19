import RealityKit
import UIKit

/// Builds the cartoon world out of simple shapes: Biscuit, the obstacles, the
/// track and the finish gate. Everything is a flat-coloured primitive, in the
/// look of the design file's art.
@MainActor
enum SceneBuilder {
    // MARK: Parts

    static func material(_ color: UIColor) -> SimpleMaterial {
        SimpleMaterial(color: color, roughness: 0.85, isMetallic: false)
    }

    static func part(
        _ mesh: MeshResource,
        _ color: UIColor,
        at position: SIMD3<Float> = .zero,
        scale: SIMD3<Float> = .one,
        unlit: Bool = false
    ) -> ModelEntity {
        let entity = ModelEntity(mesh: mesh, materials: [unlit ? UnlitMaterial(color: color) : material(color)])
        entity.position = position
        entity.scale = scale
        return entity
    }

    static func sphere(_ radius: Float, _ color: UIColor, at position: SIMD3<Float> = .zero, scale: SIMD3<Float> = .one) -> ModelEntity {
        part(.generateSphere(radius: radius), color, at: position, scale: scale)
    }

    static func box(_ size: SIMD3<Float>, _ color: UIColor, at position: SIMD3<Float> = .zero, corner: Float = 0.02, unlit: Bool = false) -> ModelEntity {
        part(.generateBox(size: size, cornerRadius: corner), color, at: position, unlit: unlit)
    }

    static func cylinder(_ height: Float, _ radius: Float, _ color: UIColor, at position: SIMD3<Float> = .zero) -> ModelEntity {
        part(.generateCylinder(height: height, radius: radius), color, at: position)
    }

    // MARK: Dog

    final class Dog {
        let root = Entity()
        /// Hip pivots: front left, front right, back left, back right.
        let legs: [Entity]
        let tail = Entity()
        let body = Entity()
        let cheetah: Entity

        init(_ c: SceneColors) {
            // Body: a long barrel, cream underneath, with a round rump and chest.
            body.addChild(sphere(0.36, c.fur, at: [0, 0.72, 0.1], scale: [0.95, 0.85, 1.55]))
            body.addChild(sphere(0.3, c.fur, at: [0, 0.74, -0.32], scale: [1, 0.95, 1.0]))
            body.addChild(sphere(0.22, c.snout, at: [0, 0.55, -0.02], scale: [0.95, 0.5, 1.9]))
            // A saddle of darker fur along the back.
            body.addChild(sphere(0.26, c.furShade, at: [0, 0.93, 0.12], scale: [0.85, 0.3, 1.45]))
            // Head: round, with a cream muzzle, a dark nose and big eyes.
            body.addChild(sphere(0.31, c.fur, at: [0, 1.06, -0.66]))
            body.addChild(sphere(0.16, c.snout, at: [0, 0.97, -0.93], scale: [1, 0.8, 1.2]))
            body.addChild(sphere(0.06, c.ink, at: [0, 1.02, -1.07], scale: [1.2, 0.9, 1]))
            for side: Float in [-1, 1] {
                body.addChild(sphere(0.062, c.ink, at: [side * 0.13, 1.14, -0.88]))
                body.addChild(sphere(0.022, c.cloud, at: [side * 0.12, 1.17, -0.93]))
                let ear = sphere(0.15, c.ear, at: [side * 0.28, 1.04, -0.6], scale: [0.4, 1.25, 0.8])
                ear.orientation = simd_quatf(angle: side * 0.45, axis: [0, 0, 1])
                body.addChild(ear)
            }
            let collar = cylinder(0.08, 0.27, c.collar, at: [0, 0.93, -0.5])
            collar.orientation = simd_quatf(angle: 0.9, axis: [1, 0, 0])
            body.addChild(collar)
            // Tail: a curl of fur balls that wags from the rump.
            tail.position = [0, 0.82, 0.62]
            for (position, radius): (SIMD3<Float>, Float) in [([0, 0.04, 0.08], 0.085), ([0, 0.14, 0.17], 0.075), ([0, 0.26, 0.2], 0.068), ([0, 0.37, 0.15], 0.06)] {
                tail.addChild(sphere(radius, c.furShade, at: position))
            }
            tail.addChild(sphere(0.05, c.snout, at: [0, 0.44, 0.07]))
            body.addChild(tail)
            // Legs: thigh, shin and a cream paw, swinging from the hips.
            var legs: [Entity] = []
            for (x, z): (Float, Float) in [(-0.2, -0.42), (0.2, -0.42), (-0.2, 0.55), (0.2, 0.55)] {
                let hip = Entity()
                hip.position = [x, 0.6, z]
                hip.addChild(sphere(0.12, c.fur, at: [0, -0.1, 0], scale: [1, 1.8, 1.1]))
                hip.addChild(sphere(0.075, c.furShade, at: [0, -0.34, 0], scale: [1, 2.3, 1]))
                hip.addChild(sphere(0.105, c.snout, at: [0, -0.52, -0.04], scale: [1, 0.62, 1.5]))
                body.addChild(hip)
                legs.append(hip)
            }
            self.legs = legs
            root.addChild(body)
            // A cheetah to ride, hidden until needed.
            cheetah = SceneBuilder.makeCheetah(c)
            cheetah.isEnabled = false
            root.addChild(cheetah)
        }
    }

    // MARK: Obstacles

    static func makeSnail(_ c: SceneColors) -> Entity {
        let e = Entity()
        e.addChild(sphere(0.3, c.snail, at: [0, 0.15, 0], scale: [0.8, 0.55, 1.7]))
        let shell = sphere(0.3, c.snailShell, at: [0, 0.5, 0.15])
        e.addChild(shell)
        e.addChild(sphere(0.14, c.snail, at: [0, 0.5, 0.15], scale: [0.35, 1, 1]))
        for side: Float in [-1, 1] {
            e.addChild(cylinder(0.28, 0.025, c.snail, at: [side * 0.1, 0.38, -0.4]))
            e.addChild(sphere(0.05, c.ink, at: [side * 0.1, 0.55, -0.4]))
        }
        e.scale = [1.4, 1.4, 1.4]
        return e
    }

    static func makeTurtle(_ c: SceneColors) -> Entity {
        let e = Entity()
        e.addChild(sphere(0.5, c.turtleShell, at: [0, 0.35, 0], scale: [1, 0.62, 1.15]))
        e.addChild(sphere(0.26, c.turtle, at: [0, 0.3, 0], scale: [1.05, 0.25, 1.2]))
        e.addChild(sphere(0.18, c.turtle, at: [0, 0.38, -0.62], scale: [1, 0.95, 1.1]))
        e.addChild(sphere(0.03, c.ink, at: [-0.07, 0.43, -0.76]))
        e.addChild(sphere(0.03, c.ink, at: [0.07, 0.43, -0.76]))
        for (x, z): (Float, Float) in [(-0.38, -0.3), (0.38, -0.3), (-0.38, 0.35), (0.38, 0.35)] {
            e.addChild(sphere(0.13, c.turtle, at: [x, 0.1, z], scale: [1, 0.7, 1.2]))
        }
        e.scale = [1.5, 1.5, 1.5]
        return e
    }

    static func makeSloth(_ c: SceneColors) -> Entity {
        let e = Entity()
        // Two posts and a beam to hang from; the dog ducks under the sloth.
        for side: Float in [-1, 1] {
            e.addChild(cylinder(2.7, 0.09, c.ear, at: [side * 1.5, 1.35, 0]))
        }
        let beam = cylinder(3.1, 0.09, c.ear, at: [0, 2.65, 0])
        beam.orientation = simd_quatf(angle: .pi / 2, axis: [0, 0, 1])
        e.addChild(beam)
        e.addChild(sphere(0.42, c.sloth, at: [0, 2.05, 0], scale: [1, 1.15, 0.9]))
        e.addChild(sphere(0.26, c.sloth, at: [0, 1.62, -0.05]))
        e.addChild(sphere(0.17, c.snout, at: [0, 1.62, -0.2], scale: [1.2, 0.9, 0.5]))
        e.addChild(sphere(0.03, c.ink, at: [-0.07, 1.65, -0.24]))
        e.addChild(sphere(0.03, c.ink, at: [0.07, 1.65, -0.24]))
        for side: Float in [-1, 1] {
            let arm = cylinder(0.75, 0.06, c.sloth, at: [side * 0.38, 2.35, 0])
            arm.orientation = simd_quatf(angle: side * -0.35, axis: [0, 0, 1])
            e.addChild(arm)
        }
        return e
    }

    static func makeFood(_ c: SceneColors) -> Entity {
        let e = Entity()
        let meat = sphere(0.3, c.food, at: [0, 0.8, 0], scale: [1, 0.85, 1.2])
        e.addChild(meat)
        let bone = cylinder(0.5, 0.05, c.snout, at: [0, 0.8, 0.45])
        bone.orientation = simd_quatf(angle: .pi / 2, axis: [1, 0, 0])
        e.addChild(bone)
        e.addChild(sphere(0.08, c.snout, at: [0.06, 0.8, 0.72]))
        e.addChild(sphere(0.08, c.snout, at: [-0.06, 0.8, 0.72]))
        return e
    }

    static func makeTreadmill(_ c: SceneColors, belt: Float = 3.4) -> Entity {
        let e = Entity()
        e.addChild(box([1.7, 0.22, belt], c.treadmill, at: [0, 0.11, 0], corner: 0.1))
        e.addChild(box([1.3, 0.04, belt - 0.3], c.ink, at: [0, 0.23, 0], corner: 0.02))
        for i in -2...2 {
            e.addChild(box([1.2, 0.02, 0.1], c.cloud, at: [0, 0.255, Float(i) * 0.55], corner: 0.01))
        }
        for z in [-belt / 2, belt / 2] {
            for side: Float in [-1, 1] {
                e.addChild(sphere(0.1, c.boost, at: [side * 0.78, 0.2, z]))
            }
        }
        return e
    }

    static func makeCheetah(_ c: SceneColors) -> Entity {
        let e = Entity()
        e.addChild(sphere(0.4, c.cheetah, at: [0, 0.75, 0.1], scale: [0.85, 0.75, 2.0]))
        let neck = cylinder(0.5, 0.17, c.cheetah, at: [0, 1.0, -0.65])
        neck.orientation = simd_quatf(angle: -0.5, axis: [1, 0, 0])
        e.addChild(neck)
        e.addChild(sphere(0.25, c.cheetah, at: [0, 1.25, -0.92], scale: [1, 0.95, 1.05]))
        e.addChild(sphere(0.03, c.ink, at: [-0.1, 1.3, -1.12]))
        e.addChild(sphere(0.03, c.ink, at: [0.1, 1.3, -1.12]))
        e.addChild(sphere(0.045, c.ink, at: [0, 1.22, -1.16]))
        for side: Float in [-1, 1] {
            e.addChild(sphere(0.08, c.cheetah, at: [side * 0.18, 1.48, -0.85], scale: [1, 1, 0.6]))
        }
        for (i, spot): (Int, SIMD3<Float>) in [[-0.25, 0.95, 0.0], [0.25, 0.9, 0.3], [-0.2, 0.85, 0.65], [0.28, 1.0, -0.2], [0, 1.1, 0.4]].enumerated() {
            _ = i
            e.addChild(sphere(0.07, c.ink, at: spot, scale: [1, 0.5, 1]))
        }
        for (x, z): (Float, Float) in [(-0.2, -0.45), (0.2, -0.45), (-0.2, 0.7), (0.2, 0.7)] {
            e.addChild(sphere(0.11, c.cheetah, at: [x, 0.5, z], scale: [1, 2.6, 1.1]))
            e.addChild(sphere(0.1, c.furShade, at: [x, 0.07, z - 0.03], scale: [1, 0.7, 1.5]))
        }
        let tail = cylinder(0.9, 0.06, c.cheetah, at: [0, 0.95, 1.05])
        tail.orientation = simd_quatf(angle: 1.1, axis: [1, 0, 0])
        e.addChild(tail)
        return e
    }

    static func makeFinishGate(_ c: SceneColors) -> Entity {
        let e = Entity()
        for side: Float in [-1, 1] {
            e.addChild(cylinder(3.4, 0.12, c.finishDark, at: [side * 3.0, 1.7, 0]))
        }
        // A banner of black and white squares.
        let columns = 12
        let width: Float = 6.2 / Float(columns)
        for column in 0..<columns {
            for row in 0..<2 {
                let dark = (column + row) % 2 == 0
                e.addChild(box(
                    [width, 0.4, 0.1],
                    dark ? c.finishDark : c.finishLight,
                    at: [-3.1 + width * (Float(column) + 0.5), 3.0 + Float(row) * 0.4, 0],
                    corner: 0
                ))
            }
        }
        // The line on the ground.
        for column in 0..<columns * 2 {
            for row in 0..<2 {
                let dark = (column + row) % 2 == 0
                let size: Float = 5.0 / Float(columns * 2)
                e.addChild(box(
                    [size, 0.02, 0.3],
                    dark ? c.finishDark : c.finishLight,
                    at: [-2.5 + size * (Float(column) + 0.5), 0.01, Float(row) * 0.3 - 0.15],
                    corner: 0
                ))
            }
        }
        return e
    }
}
