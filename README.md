# Liquid Glass Lab

**A small macOS app for feeling out springs, snapping and glass in SwiftUI.** Pick a spring, drag the keycaps, change a number, drag again.

![Four glass keycaps beside controls for duration, bounce, snap and viscosity](docs/screenshot.jpg)

## Open It

Open `LiquidGlassLab/LiquidGlassLab.xcodeproj` in Xcode, choose the `LiquidGlassLab` scheme, then run or preview on "My Mac".

The Swift package is still here for command-line builds, but Xcode previews should use the `.xcodeproj`. The project has `ENABLE_DEBUG_DYLIB = YES` enabled for Debug builds, which Xcode now requires for app previews.

## What To Tinker With

- `LiquidGlassLab/Sources/LiquidGlassLab/ContentView.swift` contains the playground UI and previews.
- `SpringPreset` maps the segmented control to `.smooth`, `.snappy`, and `.bouncy` animations.
- `DraggableGlassBlob` combines `DragGesture`, predicted end translation, nearest-anchor snapping, and spring retargeting.
- `LiquidMesh` uses `Canvas` filters to make nearby blobs visually merge like liquid.
- `GlassSurfaceModifier` is a reusable material/highlight/shadow recipe for frosted-glass controls.
- `ReorderShelf` is a small pure-SwiftUI reorder playground inspired by package-style drag APIs.

## Inspiration

- <https://github.com/amosgyamfi/open-swiftui-animations>
- <https://github.com/GetStream/swiftui-spring-animations>
- <https://github.com/FluidGroup/swiftui-snap-dragging-modifier>
- <https://github.com/mufasayc/Dragula>
