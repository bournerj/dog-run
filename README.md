# Dog Run

A 3D timing game for iPhone and iPad. Biscuit the dog runs on his own; the player's one input is a tap, timed to the ring that closes around each obstacle. Reach the finish line as fast as you can.

The design is in the Paper file "Dog Run" (see `AGENTS.md`). The shared rules for design and code are in `~/code/rb/shared/AGENTS.md`.

## What is built

A playable first slice: Home → Courses → 3-2-1 countdown with launch tap → Run (HUD, 3D scene, hints, pause) → Results (stars, best time). Five courses, light and dark, iPhone and iPad.

Not built yet (designed in Paper): Shop, Settings (including the Timing assist picker), Tutorial, Achievements, the iPad landscape layouts, and the Increase Contrast variant. Timing assist is in the rules already: VoiceOver and Switch Control get "Wait for me" automatically.

## Layout

```
App/Sources          composition root and navigation
Modules/Sources
  Cache, CacheTest   saved values on disk, and an in-memory twin for tests
  DesignSystem       tokens, components and the RealityKit scene (DSRunScene)
  RunComponent       courses and the run rules (speed, boosts, tap timing)
  ProgressComponent  best times and stars
  HomeUI, RunUI, ResultsUI
Modules/Tests        tests for every module
scripts              checks and test runner
```

## Working on it

```bash
xcodegen generate
open DogRun.xcodeproj
scripts/test-all.sh
```

Copy `Config/Local.xcconfig.example` to `Config/Local.xcconfig` to set your team and bundle ID prefix.

## Things to know

- **One 3D scene at a time.** RealityKit draws nothing in a second scene while another is alive, so `RootNavigation` removes Home while a run is on screen. Keep it that way, or the Run screen turns blank.
- **The tuning numbers** (speeds, boost sizes, tap windows, course lengths and times) are proposals. They live in `RunTuning.swift`, `RunEngine.effect(of:grade:)` and `LevelCatalog.swift`.
- **The 3D art** is built from primitives in `SceneBuilder.swift`. It stands in for modelled characters.
