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

        init(_ c: SceneColors, gear: DSDogOutfit.Gear = .none) {
            // Body: a long, slim barrel. The back and sides are fur; the belly is cream.
            body.addChild(sphere(0.34, c.fur, at: [0, 0.74, 0.12], scale: [0.78, 0.82, 1.7]))
            body.addChild(sphere(0.27, c.fur, at: [0, 0.76, -0.38], scale: [0.85, 0.95, 0.95]))
            body.addChild(sphere(0.26, c.snout, at: [0, 0.6, 0.0], scale: [0.7, 0.45, 1.95]))
            // Head: smaller than the first try, with a long cream muzzle and dark nose.
            body.addChild(sphere(0.25, c.fur, at: [0, 1.04, -0.68]))
            body.addChild(sphere(0.135, c.snout, at: [0, 0.97, -0.92], scale: [0.95, 0.8, 1.35]))
            body.addChild(sphere(0.055, c.ink, at: [0, 1.01, -1.06], scale: [1.2, 0.9, 1]))
            for side: Float in [-1, 1] {
                body.addChild(sphere(0.05, c.ink, at: [side * 0.12, 1.12, -0.87]))
                body.addChild(sphere(0.018, c.cloud, at: [side * 0.11, 1.145, -0.91]))
                // Ears hang from the top of the head, darker than the fur.
                let ear = sphere(0.13, c.ear, at: [side * 0.24, 1.06, -0.64], scale: [0.35, 1.3, 0.75])
                ear.orientation = simd_quatf(angle: side * 0.5, axis: [0, 0, 1])
                body.addChild(ear)
            }
            let collar = cylinder(0.07, 0.22, c.collar, at: [0, 0.92, -0.52])
            collar.orientation = simd_quatf(angle: 0.9, axis: [1, 0, 0])
            body.addChild(collar)
            switch gear {
            case .none:
                break
            case .shades:
                // Two dark lenses over the eyes, joined by a bridge.
                for side: Float in [-1, 1] {
                    body.addChild(box([0.1, 0.07, 0.03], c.ink, at: [side * 0.12, 1.12, -0.9], corner: 0.02))
                }
                body.addChild(box([0.14, 0.015, 0.02], c.ink, at: [0, 1.135, -0.9], corner: 0.005))
            case .cap:
                // A rounded crown on top of the head with a short brim.
                body.addChild(sphere(0.27, c.slow, at: [0, 1.13, -0.66], scale: [1, 0.72, 1]))
                body.addChild(box([0.32, 0.02, 0.2], c.slow, at: [0, 1.1, -0.92], corner: 0.01))
            }
            // Tail: a tapered flick, up and back from the rump, with a darker tip.
            tail.position = [0, 0.86, 0.66]
            for step in 0..<10 {
                let t = Float(step) / 9
                tail.addChild(sphere(0.075 - 0.04 * t, c.furShade, at: [0, 0.04 + 0.5 * t, 0.26 * t * t]))
            }
            body.addChild(tail)
            // Legs: slim and straight, brown, with a small cream paw.
            var legs: [Entity] = []
            for (x, z): (Float, Float) in [(-0.17, -0.42), (0.17, -0.42), (-0.17, 0.6), (0.17, 0.6)] {
                let hip = Entity()
                hip.position = [x, 0.6, z]
                hip.addChild(sphere(0.1, c.furShade, at: [0, -0.18, 0], scale: [1, 2.6, 1]))
                hip.addChild(sphere(0.1, c.snout, at: [0, -0.46, -0.03], scale: [1, 0.65, 1.4]))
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

    // MARK: Markers

    /// A flat triangle in the XY plane, facing the chase camera.
    private static func triangleMesh(pointingUp: Bool, width: Float, height: Float) -> MeshResource {
        let half = width / 2
        var descriptor = MeshDescriptor(name: "arrow")
        descriptor.positions = MeshBuffer(pointingUp
            ? [SIMD3<Float>(-half, 0, 0), SIMD3<Float>(half, 0, 0), SIMD3<Float>(0, height, 0)]
            : [SIMD3<Float>(-half, height, 0), SIMD3<Float>(0, 0, 0), SIMD3<Float>(half, height, 0)])
        descriptor.normals = MeshBuffer([SIMD3<Float>](repeating: [0, 0, 1], count: 3))
        descriptor.textureCoordinates = MeshBuffer([SIMD2<Float>](repeating: [0.5, 0.5], count: 3))
        descriptor.primitives = .triangles([0, 1, 2])
        return (try? MeshResource.generate(from: [descriptor])) ?? .generateBox(size: 0.1)
    }

    private static func flat(_ mesh: MeshResource, _ color: UIColor, at position: SIMD3<Float>) -> ModelEntity {
        var material = SimpleMaterial(color: color, roughness: 1, isMetallic: false)
        material.faceCulling = .none
        let entity = ModelEntity(mesh: mesh, materials: [material])
        entity.position = position
        return entity
    }

    /// Two white arrows with a dark rim, floating above an obstacle: up means
    /// jump, down means crouch. The same marker for good and bad.
    static func makeArrows(_ c: SceneColors, up: Bool, at height: Float) -> Entity {
        let e = Entity()
        let width: Float = 0.85
        let tall: Float = 0.7
        for index in 0..<2 {
            let y = height + Float(index) * tall * 0.85
            let z = Float(index) * 0.03
            e.addChild(flat(triangleMesh(pointingUp: up, width: width * 1.32, height: tall * 1.3), c.ink, at: [0, y - tall * 0.12, z - 0.01]))
            e.addChild(flat(triangleMesh(pointingUp: up, width: width, height: tall), .white, at: [0, y, z]))
        }
        return e
    }

    /// A square teal pad with a dark edge and white dashes: the ground you must
    /// not touch.
    static func makePad(_ c: SceneColors, width: Float, depth: Float) -> Entity {
        let e = Entity()
        e.addChild(box([width + 0.2, 0.03, depth + 0.2], c.ink, at: [0, 0.035, 0], corner: 0))
        e.addChild(box([width, 0.04, depth], c.slow, at: [0, 0.045, 0], corner: 0))
        let inset: Float = 0.22
        let hx = width / 2 - inset
        let hz = depth / 2 - inset
        func dashes(from a: SIMD2<Float>, to b: SIMD2<Float>) {
            let length = simd_length(b - a)
            let count = max(2, Int(length / 0.55))
            for step in 0..<count {
                let t = (Float(step) + 0.5) / Float(count)
                let p = a + (b - a) * t
                let alongX = abs(b.x - a.x) > abs(b.y - a.y)
                e.addChild(box(
                    alongX ? [length / Float(count) * 0.55, 0.02, 0.07] : [0.07, 0.02, length / Float(count) * 0.55],
                    UIColor.white, at: [p.x, 0.075, p.y], corner: 0
                ))
            }
        }
        dashes(from: [-hx, -hz], to: [hx, -hz])
        dashes(from: [-hx, hz], to: [hx, hz])
        dashes(from: [-hx, -hz], to: [-hx, hz])
        dashes(from: [hx, -hz], to: [hx, hz])
        return e
    }

    /// A round gold ring with a dark rim: collect it by running into it.
    static func makeRing(_ c: SceneColors, radiusX: Float, radiusZ: Float) -> Entity {
        let e = Entity()
        let segments = 32
        for index in 0..<segments {
            let angle = Float(index) / Float(segments) * 2 * .pi
            let x = radiusX * cos(angle)
            let z = radiusZ * sin(angle)
            // Tangent of the ellipse, for the segment's heading.
            let tangent = atan2(radiusZ * cos(angle), -radiusX * sin(angle))
            let length = Float(2) * .pi * max(radiusX, radiusZ) / Float(segments) * 1.25
            let rim = box([length, 0.03, 0.74], c.ink, at: [x, 0.035, z], corner: 0)
            rim.orientation = simd_quatf(angle: -tangent, axis: [0, 1, 0])
            e.addChild(rim)
            let gold = box([length, 0.04, 0.5], c.boost, at: [x, 0.05, z], corner: 0)
            gold.orientation = simd_quatf(angle: -tangent, axis: [0, 1, 0])
            e.addChild(gold)
        }
        return e
    }

    /// An obstacle on its own marker, so the marker keeps still while the
    /// obstacle itself moves.
    static func marked(_ item: Entity, with markers: Entity...) -> Entity {
        let e = Entity()
        for marker in markers { e.addChild(marker) }
        e.addChild(item)
        return e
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
        return marked(e, with: makePad(c, width: 2.6, depth: 3.2), makeArrows(c, up: true, at: 1.7))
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
        return marked(e, with: makePad(c, width: 3.0, depth: 3.4), makeArrows(c, up: true, at: 1.6))
    }

    static func makeSloth(_ c: SceneColors) -> Entity {
        let e = Entity()
        // Two posts and a beam to hang from; the dog ducks under the sloth.
        for side: Float in [-1, 1] {
            e.addChild(cylinder(2.7, 0.09, c.ear, at: [side * 1.5, 1.35, 0]))
        }
        let beam = cylinder(3.1, 0.12, c.slow, at: [0, 2.65, 0])
        beam.orientation = simd_quatf(angle: .pi / 2, axis: [0, 0, 1])
        e.addChild(beam)
        for index in 0..<8 {
            let stripe = box([0.1, 0.2, 0.05], UIColor.white, at: [-1.4 + Float(index) * 0.4, 2.65, 0.1], corner: 0.01)
            stripe.orientation = simd_quatf(angle: 0.7, axis: [0, 0, 1])
            e.addChild(stripe)
        }
        e.addChild(makePad(c, width: 3.4, depth: 1.8))
        e.addChild(makeArrows(c, up: false, at: 3.1))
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

    /// The treat sits in a ring on the ground; a floating one also gets the
    /// jump arrows. The treat itself is the child named "item".
    static func makeFood(_ c: SceneColors, elevated: Bool) -> Entity {
        let item = makeFoodItem(c)
        item.name = "item"
        var markers: [Entity] = [makeRing(c, radiusX: 1.0, radiusZ: 1.0)]
        if elevated { markers.append(makeArrows(c, up: true, at: 2.6)) }
        let e = Entity()
        for marker in markers { e.addChild(marker) }
        e.addChild(item)
        return e
    }

    private static func makeFoodItem(_ c: SceneColors) -> Entity {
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
