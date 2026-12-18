import SwiftUI
#if SWIFT_PACKAGE
import LiquidGlassLab
#endif

@main
struct LiquidGlassLabApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .frame(minWidth: 980, minHeight: 680)
        }
    }
}
