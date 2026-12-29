# Liquid Glass Lab

**A Mac app for playing with glass.** Drag drops of it over a picture, change what they're made of, and see how the light bends. Then compare with the glass Apple built into macOS.

![Two drops of glass joining over a field of poppies, with controls for refraction, depth and colour split](docs/screenshot.jpg)

## Three experiments

### Lens

Glass made by hand in a Metal shader. Drag the drops: they stretch as they move, bounce off the edges, and join when they come close.

![The same glass over straight coloured lines, which bend at its edges](docs/lines.jpg)

| Control | What it changes |
|---|---|
| Refractive index | How strongly light bends. Water is 1.33, glass 1.52, ruby 1.77 and diamond 2.42 |
| Edge depth | How wide the rounded edge is. Wide enough, and the whole drop becomes a dome |
| Pull between drops | How far apart two drops start to join |
| Colour split | How much more blue bends than red, which gives the rainbow edges |
| Frost | How far each ray is scattered |

### Springs

Four keycaps to throw. The curve is the spring itself, with how far it overshoots and when it settles, and a dot runs along it as the key flies.

![Four coloured keycaps, one in flight, beside the curve of its spring](docs/springs.jpg)

### Apple's glass

The system's own `glassEffect`, with what Apple lets you change: regular, clear or tinted, and how near two pieces must be to join.

## How the lens works

For every pixel, the shader asks where the light that reaches your eye came from.

1. **Shape.** Each drop is a [signed distance function](https://iquilezles.org/articles/distfunctions2d/): a formula for how far a point is from its edge. A [smooth minimum](https://iquilezles.org/articles/smin/) joins them, which is what makes the neck between two drops.
2. **Surface.** That distance becomes a height. The edge is a quarter of a squircle, because a plain circle leaves a visible crease where the flat top begins.
3. **Bending.** The slope there gives the direction the surface faces. Snell's law bends a ray that goes straight down, once each for red, green and blue, and the picture is read where each one lands.
4. **Shine.** Steep surfaces mirror more light, by [Schlick's approximation](https://doi.org/10.1111/1467-8659.1330233), with one lamp at the top left.

It is a simplification: a ray bends once, on the way in, and never bounces inside.

The numbers under the spring curve are read off the curve: the highest point, and the last moment it is more than 1% away from the end. **Throw** sets how much of the speed counts. SwiftUI predicts where a drag would coast to, and the key goes to the free spot nearest that point.

## Run it

Needs macOS 15 and Xcode 26. Open `LiquidGlassLab/LiquidGlassLab.xcodeproj` and run it on **My Mac**. On macOS 15 a blurred material stands in for Apple's glass; that has not been tried on a real macOS 15 Mac.

The shader is in [`GlassShader.swift`](LiquidGlassLab/App/GlassShader.swift) and is compiled when the app starts, so you don't need Xcode's separate Metal Toolchain.

## Credits

The [poppy field](https://commons.wikimedia.org/wiki/File:Poppy_field,_Oberauroff,_detail.jpg) is by Gerda Arendt, CC0. The springs grew out of [open-swiftui-animations](https://github.com/amosgyamfi/open-swiftui-animations), [swiftui-spring-animations](https://github.com/GetStream/swiftui-spring-animations) and [swiftui-snap-dragging-modifier](https://github.com/FluidGroup/swiftui-snap-dragging-modifier).
