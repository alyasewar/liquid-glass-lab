# Liquid Glass Lab

**A small macOS app for feeling out springs, snapping and glass in SwiftUI.** Pick a spring, drag the keycaps, change a number, drag again.

![Four glass keycaps beside controls for duration, bounce, snap and viscosity](docs/screenshot.jpg)

## Two surfaces

- **Keycaps.** Four glass keys you can throw around. Four sliders change how they move, and a snap grid pulls them into place.
- **Pure Glass.** A search field, a dock and a magnifier over a moving background, to see how clear glass bends what is behind it.

## What the sliders do

| Slider | In the code |
|---|---|
| Duration, Bounce | SwiftUI's `spring(duration:bounce:)`: roughly how long it takes, and how far it overshoots |
| Snap | How much of the throw counts. SwiftUI predicts where a drag would coast to, and the key goes to the anchor nearest that point, not nearest your finger |
| Viscosity | The blur behind the keys, from 24 to 46 points, so the glow of two close keys runs together |

The glass is Apple's own `glassEffect` on macOS 26. On macOS 15 a blurred material with a highlight and a shadow stands in for it.

## Run it

Needs macOS 15 and Xcode 16 or newer. Building with the real glass needs Xcode 26.

Open `LiquidGlassLab/LiquidGlassLab.xcodeproj`, choose the `LiquidGlassLab` scheme and run it on **My Mac**. Everything is in one file, `ContentView.swift`; start with `DraggableGlassBlob` for the dragging and `LiquidMesh` for the blur.

## Inspiration

[open-swiftui-animations](https://github.com/amosgyamfi/open-swiftui-animations), [swiftui-spring-animations](https://github.com/GetStream/swiftui-spring-animations), [swiftui-snap-dragging-modifier](https://github.com/FluidGroup/swiftui-snap-dragging-modifier) and [Dragula](https://github.com/mufasayc/Dragula).
