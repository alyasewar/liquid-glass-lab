import SwiftUI

@main
struct LiquidGlassLabApp: App {
    var body: some Scene {
        WindowGroup("Liquid Glass Lab") {
            LabWindow().frame(minWidth: 860, minHeight: 600)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1280, height: 820)
    }
}
