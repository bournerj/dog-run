import SwiftUI
import UIKit

/// The scene's colours, resolved for the current look. RealityKit materials
/// need concrete colours, so the design tokens are resolved once per look.
struct SceneColors {
    let sky, cloud, grass, lane: UIColor
    let fur, furShade, ear, snout, ink, collar: UIColor
    let turtle, turtleShell, sloth, snail, snailShell: UIColor
    let cheetah, treadmill, food, boost: UIColor
    let finishDark, finishLight: UIColor

    init(scheme: ColorScheme) {
        let traits = UITraitCollection(userInterfaceStyle: scheme == .dark ? .dark : .light)
        func resolve(_ color: Color) -> UIColor { UIColor(color).resolvedColor(with: traits) }
        sky = resolve(DSColor.sky)
        cloud = resolve(DSColor.skyCloud)
        grass = resolve(DSColor.track)
        lane = resolve(DSColor.trackLane)
        fur = resolve(DSColor.dogFur)
        furShade = resolve(DSColor.dogFurShade)
        ear = resolve(DSColor.dogEar)
        snout = resolve(DSColor.dogSnout)
        ink = resolve(DSColor.dogInk)
        collar = resolve(DSColor.dogCollar)
        turtle = resolve(DSColor.turtle)
        turtleShell = resolve(DSColor.turtleShell)
        sloth = resolve(DSColor.sloth)
        snail = resolve(DSColor.snail)
        snailShell = resolve(DSColor.snailShell)
        cheetah = resolve(DSColor.cheetah)
        treadmill = resolve(DSColor.treadmill)
        food = resolve(DSColor.food)
        boost = resolve(DSColor.boost)
        finishDark = resolve(DSColor.finishDark)
        finishLight = resolve(DSColor.finishLight)
    }
}
