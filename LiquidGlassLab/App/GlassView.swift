import MetalKit
import SwiftUI

/// The numbers the shader reads, laid out as it expects them.
struct GlassNumbers { var size = SIMD2<Float>(), melt: Float = 0, index: Float = 0, depth: Float = 0, split: Float = 0, frost: Float = 0, count: Int32 = 0 }

/// Draws a picture with glass over it.
struct GlassView: NSViewRepresentable {
    let scene: Scenery, size: CGSize, numbers: GlassNumbers, drops: Drops

    func makeCoordinator() -> Painter { Painter() }
    func makeNSView(context: Context) -> MTKView {
        let v = MTKView(frame: .zero, device: context.coordinator.device); v.delegate = context.coordinator; v.colorPixelFormat = .bgra8Unorm; v.colorspace = CGColorSpace(name: CGColorSpace.sRGB); v.isPaused = true; v.enableSetNeedsDisplay = true; return v
    }
    func updateNSView(_ v: MTKView, context: Context) {
        let p = context.coordinator; p.numbers = numbers; p.drops = drops; p.show(scene, at: size, scale: v.window?.backingScaleFactor ?? 2)
        // It only draws all the time while something moves.
        let still = !drops.moving; if v.isPaused != still { v.isPaused = still; v.enableSetNeedsDisplay = still }; if still { v.needsDisplay = true }
    }

    @MainActor final class Painter: NSObject, MTKViewDelegate {
        let device = MTLCreateSystemDefaultDevice()
        var numbers = GlassNumbers(), drops: Drops?
        private lazy var queue = device?.makeCommandQueue()
        private lazy var pipe: MTLRenderPipelineState? = {
            guard let device else { return nil }
            do {
                let l = try device.makeLibrary(source: glassShader, options: nil), d = MTLRenderPipelineDescriptor(); d.vertexFunction = l.makeFunction(name: "cover"); d.fragmentFunction = l.makeFunction(name: "liquidGlass"); d.colorAttachments[0].pixelFormat = .bgra8Unorm
                return try device.makeRenderPipelineState(descriptor: d)
            } catch { fatalError("The glass shader does not compile: \(error)") }
        }()
        private var picture: MTLTexture?, shown = ""

        /// The scenery is ordinary SwiftUI, painted once into a texture for each size.
        func show(_ scene: Scenery, at size: CGSize, scale: CGFloat) {
            let key = "\(scene) \(size) \(scale)"; guard key != shown, size.width > 1, let device else { return }; shown = key
            let r = ImageRenderer(content: SceneryView(scene: scene).frame(width: size.width, height: size.height).clipped()); r.scale = scale; r.isOpaque = true
            // Copied into plain 8-bit pixels, which every graphics chip reads.
            guard let image = r.cgImage, let space = CGColorSpace(name: CGColorSpace.sRGB), let c = CGContext(data: nil, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: image.width * 4, space: space, bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue) else { return }
            c.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
            let d = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm, width: image.width, height: image.height, mipmapped: true)
            guard let bytes = c.data, let t = device.makeTexture(descriptor: d), let b = queue?.makeCommandBuffer(), let e = b.makeBlitCommandEncoder() else { return }
            t.replace(region: MTLRegionMake2D(0, 0, image.width, image.height), mipmapLevel: 0, withBytes: bytes, bytesPerRow: image.width * 4)
            e.generateMipmaps(for: t); e.endEncoding(); b.commit(); picture = t
        }

        func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}
        func draw(in view: MTKView) {
            guard let picture, let pipe, let drops, let pass = view.currentRenderPassDescriptor, let b = queue?.makeCommandBuffer(), let e = b.makeRenderCommandEncoder(descriptor: pass) else { return }
            let size = view.bounds.size; drops.step(.now, in: size)
            var d = drops.numbers(in: size), n = numbers; n.size = SIMD2(Float(size.width), Float(size.height)); n.count = Int32(d.count)
            e.setRenderPipelineState(pipe); e.setFragmentTexture(picture, index: 0); e.setFragmentBytes(&n, length: MemoryLayout<GlassNumbers>.stride, index: 0); e.setFragmentBytes(&d, length: d.count * 4, index: 1)
            e.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3); e.endEncoding(); if let c = view.currentDrawable { b.present(c) }; b.commit()
        }
    }
}
