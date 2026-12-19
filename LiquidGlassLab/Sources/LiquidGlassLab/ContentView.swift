import SwiftUI

public struct ContentView: View {
    @State private var selectedLab: LabTab = .keycaps
    @State private var selectedSpring: SpringPreset = .snappy
    @State private var duration = 0.58
    @State private var bounce = 0.32
    @State private var snapStrength = 0.74
    @State private var viscosity = 0.46
    @State private var showSnapGrid = true
    @State private var selectedMode: PlaygroundMode = .glass
    @State private var blobs = LiquidBlob.samples
    @State private var chips = PlaygroundChip.samples

    public init() {}

    public var body: some View {
        HStack(spacing: 0) {
            LabSidebar(selectedLab: $selectedLab)
                .frame(width: 172)

            Divider()
                .overlay(.white.opacity(0.08))

            Group {
                switch selectedLab {
                case .keycaps:
                    keycapLab
                case .pureGlass:
                    PureGlassLab()
                }
            }
        }
        .background(LabBackground())
        .frame(minWidth: 900, minHeight: 620)
        // Every surface here is drawn for a dark room, so text must not follow a light system setting.
        .environment(\.colorScheme, .dark)
        .preferredColorScheme(.dark)
    }

    private var keycapLab: some View {
        HStack(spacing: 0) {
            ControlPanel(
                selectedSpring: $selectedSpring,
                duration: $duration,
                bounce: $bounce,
                snapStrength: $snapStrength,
                viscosity: $viscosity,
                showSnapGrid: $showSnapGrid,
                resetAction: resetPlayground
            )
            .frame(width: 328)
            .background(.black.opacity(0.18))

            Divider()
                .overlay(.white.opacity(0.08))

            LiquidPlayground(
                blobs: $blobs,
                chips: $chips,
                selectedMode: $selectedMode,
                selectedSpring: selectedSpring,
                duration: duration,
                bounce: bounce,
                snapStrength: snapStrength,
                viscosity: viscosity,
                showSnapGrid: showSnapGrid
            )
        }
    }

    private func resetPlayground() {
        withAnimation(.spring(duration: duration, bounce: bounce)) {
            blobs = LiquidBlob.samples
            chips = PlaygroundChip.samples
        }
    }
}

struct LabSidebar: View {
    @Binding var selectedLab: LabTab

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Labs")
                    .font(.system(size: 22, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.white)
                Text("Pick a surface")
                    .font(.system(size: 12))
                    .foregroundStyle(Color.white.opacity(0.62))
            }
            .padding(.bottom, 8)

            ForEach(LabTab.allCases) { tab in
                Button {
                    withAnimation(.snappy(duration: 0.22, extraBounce: 0.08)) {
                        selectedLab = tab
                    }
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: tab.symbol)
                            .font(.system(size: 15, weight: .semibold))
                            .frame(width: 20)
                        Text(tab.title)
                            .font(.system(size: 14, weight: .semibold))
                            .lineLimit(1)
                            .fixedSize()
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 12)
                    .frame(height: 42)
                    .foregroundStyle(Color.white.opacity(selectedLab == tab ? 1 : 0.7))
                    .background(selectedLab == tab ? .white.opacity(0.16) : .white.opacity(0.04), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(selectedLab == tab ? .white.opacity(0.28) : .white.opacity(0.08), lineWidth: 1)
                    }
                }
                .buttonStyle(.plain)
            }

            Spacer()
        }
        .padding(.top, 24)
        .padding(.horizontal, 14)
        .padding(.bottom, 16)
        .background(.clear)
        .nativeSidebarGlass()
    }
}

enum LabTab: String, CaseIterable, Identifiable {
    case keycaps
    case pureGlass

    var id: String { rawValue }

    var title: String {
        switch self {
        case .keycaps: "Keycaps"
        case .pureGlass: "Pure Glass"
        }
    }

    var symbol: String {
        switch self {
        case .keycaps: "keyboard"
        case .pureGlass: "circle.hexagongrid"
        }
    }
}

struct PureGlassLab: View {
    @State private var selectedItem: LiquidNavigationItem = .home
    @State private var searchText = ""
    @State private var showsAddMenu = false

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                CleanLiquidGlassBackdrop()

                LiquidGlassMagnifierBlob()
                    .position(x: proxy.size.width * 0.52, y: proxy.size.height * 0.52)
                    .zIndex(1)

                VStack(spacing: 0) {
                    GlassSearchControls(
                        searchText: $searchText,
                        selectedItem: $selectedItem
                    )
                    .zIndex(2)

                    Spacer(minLength: 28)
                    
                    LiquidGlassNavigationDock(
                        selectedItem: $selectedItem,
                        showsAddMenu: $showsAddMenu
                    )
                    .zIndex(3)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.horizontal, 36)
                .padding(.vertical, 34)
                .zIndex(2)
            }
        }
    }
}

enum LiquidNavigationItem: String, CaseIterable, Identifiable {
    case home
    case feed
    case search
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: "Home"
        case .feed: "Feed"
        case .search: "Search"
        case .settings: "Settings"
        }
    }

    var symbol: String {
        switch self {
        case .home: "house.fill"
        case .feed: "text.bubble"
        case .search: "magnifyingglass"
        case .settings: "gearshape"
        }
    }
}

enum LiquidAddAction: String, CaseIterable, Identifiable {
    case capture
    case newNote
    case importFile

    var id: String { rawValue }

    var title: String {
        switch self {
        case .capture: "Capture"
        case .newNote: "New Note"
        case .importFile: "Import"
        }
    }

    var symbol: String {
        switch self {
        case .capture: "camera.fill"
        case .newNote: "plus.square.fill"
        case .importFile: "tray.and.arrow.down.fill"
        }
    }
}

struct CleanLiquidGlassBackdrop: View {
    var body: some View {
        TimelineView(.animation) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate

            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 0.91, green: 0.93, blue: 0.95),
                        Color(red: 0.72, green: 0.78, blue: 0.84),
                        Color(red: 0.36, green: 0.42, blue: 0.49)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                FineGridTexture()
                    .opacity(0.30)
                    .scaleEffect(1.04)

                CleanBackdropPill(
                    width: 430,
                    height: 38,
                    color: .blue,
                    opacity: 0.72
                )
                .offset(x: -84, y: -132)

                CleanBackdropPill(
                    width: 520,
                    height: 42,
                    color: .green,
                    opacity: 0.58
                )
                .offset(x: 116, y: 162)

                CleanBackdropPill(
                    width: 360,
                    height: 44,
                    gradient: LinearGradient(
                        colors: [.cyan, .purple, .pink, .orange, .yellow, .green],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .offset(x: 108 + sin(time * 0.20) * 18, y: -18)

                ForEach(0..<5, id: \.self) { index in
                    CleanBackdropPanel(index: index, time: time)
                }

                RadialGradient(
                    colors: [
                        Color.green.opacity(0.42),
                        Color.green.opacity(0.16),
                        .clear
                    ],
                    center: UnitPoint(x: 0.50, y: 0.88),
                    startRadius: 28,
                    endRadius: 320
                )
                .blendMode(.screen)

                RadialGradient(
                    colors: [.white.opacity(0.32), .clear],
                    center: UnitPoint(x: 0.18, y: 0.12),
                    startRadius: 20,
                    endRadius: 420
                )
            }
            .ignoresSafeArea()
        }
    }
}

struct CleanBackdropPill: View {
    let width: CGFloat
    let height: CGFloat
    var color: Color = .white
    var opacity: Double = 0.34
    var gradient: LinearGradient?

    var body: some View {
        Capsule()
            .fill(
                gradient ?? LinearGradient(
                    colors: [color.opacity(opacity), color.opacity(opacity * 0.72)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(width: width, height: height)
            .shadow(color: color.opacity(0.14), radius: 24, y: 16)
    }
}

struct CleanBackdropPanel: View {
    let index: Int
    let time: TimeInterval

    var body: some View {
        let x = CGFloat(index - 2) * 124 + CGFloat(sin(time * 0.12 + Double(index))) * 8
        let y = CGFloat(index % 3) * 98 - 88 + CGFloat(cos(time * 0.10 + Double(index))) * 6

        RoundedRectangle(cornerRadius: 24, style: .continuous)
            .fill(.white.opacity(index.isMultiple(of: 2) ? 0.28 : 0.18))
            .frame(width: 150 + CGFloat(index % 2) * 62, height: 72)
            .overlay {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(.white.opacity(0.38), lineWidth: 1)
            }
            .rotationEffect(.degrees(Double(index * 8) - 16))
            .offset(x: x, y: y)
    }
}

struct GlassSearchControls: View {
    @Binding var searchText: String
    @Binding var selectedItem: LiquidNavigationItem
    @FocusState private var isSearchFocused: Bool

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 12) {
                TextField("", text: $searchText, prompt: Text("Search").foregroundStyle(.white.opacity(0.54)))
                    .textFieldStyle(.plain)
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .focused($isSearchFocused)
                    .onSubmit {
                        selectedItem = .search
                    }
                    .onChange(of: searchText) { _, newValue in
                        if !newValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            selectedItem = .search
                        }
                    }

                Image(systemName: "magnifyingglass")
                    .font(.system(size: 34, weight: .light))
                    .foregroundStyle(.white.opacity(0.92))
            }
            .padding(.leading, 24)
            .padding(.trailing, 20)
            .frame(width: 500, height: 64)
            .nativeClearGlass(cornerRadius: 32)
            .contentShape(Capsule())
            .simultaneousGesture(
                TapGesture().onEnded {
                    withAnimation(.snappy(duration: 0.24, extraBounce: 0.06)) {
                        selectedItem = .search
                        isSearchFocused = true
                    }
                }
            )

            HStack(spacing: 34) {
                HStack(spacing: 30) {
                    Button {
                        moveSelection(-1)
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 28, weight: .medium))
                    }
                    .buttonStyle(.plain)

                    Button {
                        moveSelection(1)
                    } label: {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 28, weight: .medium))
                    }
                    .buttonStyle(.plain)
                }
                .foregroundStyle(.white.opacity(0.94))
                .frame(width: 158, height: 66)
                .nativeClearGlass(cornerRadius: 33)

                Button {
                    searchText = ""
                    isSearchFocused = false
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 31, weight: .light))
                        .foregroundStyle(.white.opacity(0.94))
                        .frame(width: 70, height: 70)
                        .nativeClearGlass(cornerRadius: 35)
                }
                .buttonStyle(.plain)
            }

            if !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Label("Searching \(searchText)", systemImage: "magnifyingglass")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.92))
                    .padding(.horizontal, 14)
                    .frame(height: 34)
                    .nativeClearGlass(cornerRadius: 17)
                    .transition(.scale(scale: 0.92).combined(with: .opacity))
            }
        }
        .animation(.snappy(duration: 0.24, extraBounce: 0.08), value: searchText.isEmpty)
        .onChange(of: selectedItem) { _, newValue in
            if newValue == .search {
                isSearchFocused = true
            }
        }
    }

    private func moveSelection(_ direction: Int) {
        let items = LiquidNavigationItem.allCases
        guard let currentIndex = items.firstIndex(of: selectedItem) else { return }
        let nextIndex = min(max(currentIndex + direction, 0), items.count - 1)

        withAnimation(.snappy(duration: 0.28, extraBounce: 0.12)) {
            selectedItem = items[nextIndex]
        }
    }
}

struct LiquidGlassNavigationDock: View {
    @Binding var selectedItem: LiquidNavigationItem
    @Binding var showsAddMenu: Bool
    @Namespace private var dockNamespace

    var body: some View {
        ZStack(alignment: .top) {
            if showsAddMenu {
                GlassAddMenu(showsAddMenu: $showsAddMenu)
                    .offset(y: -112)
                    .transition(
                        .asymmetric(
                            insertion: .scale(scale: 0.82, anchor: .bottom).combined(with: .opacity),
                            removal: .scale(scale: 0.92, anchor: .bottom).combined(with: .opacity)
                        )
                    )
                    .zIndex(3)
            }

            RoundedRectangle(cornerRadius: 52, style: .continuous)
                .fill(.white.opacity(0.05))
                .frame(width: 500, height: 166)
                .nativeClearGlass(cornerRadius: 52)
                .shadow(color: .black.opacity(0.18), radius: 38, y: 26)
                .zIndex(0)

            Button {
                withAnimation(.snappy(duration: 0.32, extraBounce: 0.14)) {
                    showsAddMenu.toggle()
                }
            } label: {
                Label("Add", systemImage: showsAddMenu ? "xmark" : "plus")
                    .labelStyle(.titleAndIcon)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                    .frame(width: 132, height: 42)
                    .contentShape(Capsule())
                    .nativeClearGlass(cornerRadius: 21)
            }
            .buttonStyle(.plain)
            .offset(y: 22)
            .zIndex(2)

            HStack(spacing: 10) {
                ForEach(LiquidNavigationItem.allCases) { item in
                    LiquidGlassDockButton(
                        item: item,
                        selectedItem: $selectedItem,
                        namespace: dockNamespace
                    )
                }
            }
            .padding(8)
            .frame(width: 468, height: 104)
            .nativeClearGlass(cornerRadius: 52)
            .contentShape(RoundedRectangle(cornerRadius: 52, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 52, style: .continuous)
                    .fill(.clear)
                    .contentShape(RoundedRectangle(cornerRadius: 52, style: .continuous))
                    .gesture(
                        DragGesture(minimumDistance: 0, coordinateSpace: .local)
                            .onChanged { value in
                                selectItem(at: value.location.x, width: 468)
                            }
                            .onEnded { value in
                                selectItem(at: value.location.x, width: 468)
                            }
                    )
            }
            .offset(y: 62)
            .zIndex(1)
        }
        .frame(width: 520, height: 198)
        .animation(.snappy(duration: 0.34, extraBounce: 0.12), value: showsAddMenu)
    }

    private func selectItem(at xPosition: CGFloat, width: CGFloat) {
        let items = LiquidNavigationItem.allCases
        let clampedX = min(max(xPosition, 0), width - 0.1)
        let index = min(items.count - 1, max(0, Int((clampedX / width) * CGFloat(items.count))))
        let item = items[index]

        guard selectedItem != item else { return }
        withAnimation(.snappy(duration: 0.24, extraBounce: 0.10)) {
            selectedItem = item
            if item == .search {
                showsAddMenu = false
            }
        }
    }
}

struct LiquidGlassDockButton: View {
    let item: LiquidNavigationItem
    @Binding var selectedItem: LiquidNavigationItem
    let namespace: Namespace.ID

    private var isSelected: Bool {
        selectedItem == item
    }

    var body: some View {
        ZStack {
            if isSelected {
                RoundedRectangle(cornerRadius: 44, style: .continuous)
                    .fill(.white.opacity(0.08))
                    .nativeClearGlass(cornerRadius: 44)
                    .matchedGeometryEffect(id: "selected-dock-item", in: namespace)
                    .shadow(color: .black.opacity(0.16), radius: 18, y: 10)
            }

            VStack(spacing: 7) {
                Image(systemName: item.symbol)
                    .font(.system(size: 25, weight: isSelected ? .semibold : .medium))
                    .symbolRenderingMode(.hierarchical)
                Text(item.title)
                    .font(.system(size: 15, weight: .medium, design: .rounded))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(width: isSelected ? 126 : 98, height: 88)
        .contentShape(RoundedRectangle(cornerRadius: 44, style: .continuous))
        .scaleEffect(isSelected ? 1.02 : 1)
    }
}

struct GlassAddMenu: View {
    @Binding var showsAddMenu: Bool

    var body: some View {
        VStack(spacing: 4) {
            ForEach(LiquidAddAction.allCases) { action in
                Button {
                    withAnimation(.snappy(duration: 0.26, extraBounce: 0.08)) {
                        showsAddMenu = false
                    }
                } label: {
                    Label(action.title, systemImage: action.symbol)
                        .labelStyle(.titleAndIcon)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(width: 154, height: 38, alignment: .leading)
                        .padding(.horizontal, 12)
                        .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(8)
        .nativeClearGlass(cornerRadius: 24)
        .shadow(color: .black.opacity(0.18), radius: 22, y: 16)
    }
}

struct FineGridTexture: View {
    var body: some View {
        Canvas { context, size in
            var path = Path()
            let step: CGFloat = 44
            var x: CGFloat = 0
            while x <= size.width {
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: size.height))
                x += step
            }

            var y: CGFloat = 0
            while y <= size.height {
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y))
                y += step
            }

            context.stroke(path, with: .color(.black.opacity(0.30)), lineWidth: 0.75)
        }
    }
}

struct LiquidGlassMagnifierBlob: View {
    @State private var restingOffset = CGSize.zero
    @GestureState private var dragOffset = CGSize.zero

    private var isDragging: Bool {
        dragOffset.width != 0 || dragOffset.height != 0
    }

    var body: some View {
        TimelineView(.animation) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate

            NativeGlassCircle()
                .frame(width: 178, height: 178)
                .overlay {
                    Circle()
                        .stroke(
                            AngularGradient(
                                colors: [
                                    .white.opacity(0.92),
                                    .white.opacity(0.18),
                                    .white.opacity(0.62),
                                    .white.opacity(0.10),
                                    .white.opacity(0.92)
                                ],
                                center: .center,
                                angle: .degrees(time * 16)
                            ),
                            lineWidth: 2
                        )
                        .padding(1)
                }
                .overlay(alignment: .topLeading) {
                    Circle()
                        .fill(.white.opacity(0.30))
                        .frame(width: 46, height: 46)
                        .blur(radius: 18)
                        .offset(x: 42, y: 34)
                        .blendMode(.screen)
                }
                .overlay {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 50, weight: .ultraLight))
                        .foregroundStyle(.white.opacity(0.72))
                        .shadow(color: .black.opacity(0.18), radius: 4, y: 2)
                }
                .shadow(color: .black.opacity(0.18), radius: 28, y: 22)
                .shadow(color: .white.opacity(0.24), radius: 18, y: -10)
                .scaleEffect(isDragging ? 1.06 : 1)
                .offset(
                    x: restingOffset.width + dragOffset.width,
                    y: restingOffset.height + dragOffset.height
                )
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .updating($dragOffset) { value, state, _ in
                            state = value.translation
                        }
                        .onEnded { value in
                            withAnimation(.snappy(duration: 0.34, extraBounce: 0.20)) {
                                restingOffset.width += value.translation.width
                                restingOffset.height += value.translation.height
                            }
                        }
                )
                .animation(.snappy(duration: 0.22, extraBounce: 0.08), value: isDragging)
        }
    }
}

struct GlassDemoStage: View {
    let selectedTool: GlassTool
    let slideAmount: Double
    @Binding var intensity: Double
    @Binding var zoom: Double

    var body: some View {
        ZStack {
            GlassStageReferenceContent(slideAmount: slideAmount, zoomAmount: zoom)
                .allowsHitTesting(false)

            switch selectedTool {
            case .slide:
                SlidingGlassSample(amount: slideAmount)
                    .allowsHitTesting(false)
            case .zoom, .liquid:
                FloatingGlassLens(intensity: $intensity, zoom: $zoom)
                    .allowsHitTesting(true)
            case .search:
                SearchStageCue()
                    .allowsHitTesting(false)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
    }
}

struct GlassStageReferenceContent: View {
    let slideAmount: Double
    let zoomAmount: Double

    var body: some View {
        TimelineView(.animation) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate

            ZStack {
                GridTexture()
                    .opacity(0.16)
                    .scaleEffect(0.9 + zoomAmount * 0.16)
                    .offset(x: (slideAmount - 0.5) * 54)

                ForEach(0..<7, id: \.self) { index in
                    SharpBackdropCard(
                        index: index,
                        slideAmount: slideAmount,
                        time: time
                    )
                    .scaleEffect(0.82)
                }
            }
        }
    }
}

struct SlidingGlassSample: View {
    let amount: Double

    var body: some View {
        GeometryReader { proxy in
            let width = min(max(proxy.size.width * 0.48, 300), 380)
            let travel = max(proxy.size.width - width - 64, 1)
            let x = 32 + width / 2 + travel * amount

            GlassCard(title: "Slide Surface", subtitle: "Native .glassEffect")
                .frame(width: width, height: 86)
                .position(x: x, y: proxy.size.height * 0.52)
                .animation(.smooth(duration: 0.18), value: amount)
        }
    }
}

struct GlassCard: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Image(systemName: "sparkle.magnifyingglass")
                    .font(.system(size: 18, weight: .semibold))
                Text(title)
                    .font(.headline)
            }

            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .nativeClearGlass(cornerRadius: 24)
    }
}

struct SearchStageCue: View {
    var body: some View {
        GlassCard(title: "Search Surface", subtitle: "Type in the native searchable panel below")
            .frame(width: 360, height: 96)
    }
}

enum GlassTool: String, CaseIterable, Identifiable {
    case slide
    case zoom
    case search
    case liquid

    var id: String { rawValue }

    var title: String {
        switch self {
        case .slide: "Slide"
        case .zoom: "Zoom"
        case .search: "Search"
        case .liquid: "Liquid"
        }
    }

    var symbol: String {
        switch self {
        case .slide: "slider.horizontal.3"
        case .zoom: "plus.magnifyingglass"
        case .search: "magnifyingglass"
        case .liquid: "drop"
        }
    }
}

struct FloatingGlassToolbar: View {
    @Binding var selectedTool: GlassTool

    var body: some View {
        HStack(spacing: 6) {
            ForEach(GlassTool.allCases) { tool in
                Button {
                    withAnimation(.snappy(duration: 0.2, extraBounce: 0.08)) {
                        selectedTool = tool
                    }
                } label: {
                    Label(tool.title, systemImage: tool.symbol)
                        .labelStyle(.titleAndIcon)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .frame(maxWidth: .infinity)
                        .frame(height: 38)
                        .foregroundStyle(selectedTool == tool ? .white : .secondary)
                        .background {
                            if selectedTool == tool {
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(Color.accentColor.opacity(0.88))
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(8)
        .frame(width: 500)
        .nativeClearGlass(cornerRadius: 27)
    }
}

struct ActiveGlassControl: View {
    let selectedTool: GlassTool
    @Binding var slideAmount: Double
    @Binding var zoomAmount: Double
    @Binding var liquidAmount: Double
    @Binding var searchText: String

    var body: some View {
        Group {
            switch selectedTool {
            case .slide:
                LiquidSlider(
                    title: "Slide",
                    value: $slideAmount,
                    range: 0...1,
                    step: 0.05,
                    display: "\(Int(slideAmount * 100))%",
                    minimumSymbol: "arrow.left",
                    maximumSymbol: "arrow.right"
                )
            case .zoom:
                LiquidSlider(
                    title: "Zoom",
                    value: $zoomAmount,
                    range: 0.8...2.6,
                    step: 0.1,
                    display: String(format: "%.1fx", zoomAmount),
                    minimumSymbol: "minus.magnifyingglass",
                    maximumSymbol: "plus.magnifyingglass"
                )
            case .search:
                GlassSearchView(searchText: $searchText)
            case .liquid:
                LiquidSlider(
                    title: "Refraction",
                    value: $liquidAmount,
                    range: 0...1,
                    step: 0.05,
                    display: "\(Int(liquidAmount * 100))%",
                    minimumSymbol: "drop",
                    maximumSymbol: "drop.fill"
                )
            }
        }
        .frame(width: 520)
        .transition(.scale(scale: 0.97).combined(with: .opacity))
    }
}

struct GlassSearchView: View {
    @Binding var searchText: String

    private let items = [
        "Liquid Glass",
        "Native glassEffect",
        "Searchable list",
        "Slide surface",
        "Zoom lens",
        "Refraction"
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                    TextField("Search...", text: $searchText)
                        .textFieldStyle(.plain)
                    if !searchText.isEmpty {
                        Button {
                            searchText = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 14)
                .frame(height: 44)
                .nativeClearGlass(cornerRadius: 16)
                .padding([.horizontal, .top], 14)
                .padding(.bottom, 10)

                List(filteredItems, id: \.self) { item in
                    Label(item, systemImage: icon(for: item))
                        .listRowBackground(Color.clear)
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .background(.clear)
            }
            .navigationTitle("Search")
            .searchable(
                text: $searchText,
                placement: .automatic,
                prompt: "Search..."
            )
            .automaticSearchToolbarBehavior()
        }
        .frame(width: 520, height: 300)
        .nativeClearGlass(cornerRadius: 28)
    }

    private var filteredItems: [String] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else { return items }
        return items.filter { $0.lowercased().contains(query) }
    }

    private func icon(for item: String) -> String {
        if item.contains("Search") { return "magnifyingglass" }
        if item.contains("Zoom") { return "plus.magnifyingglass" }
        if item.contains("Slide") { return "slider.horizontal.3" }
        return "circle.hexagongrid"
    }
}

struct LiquidSlider: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    let display: String
    let minimumSymbol: String
    let maximumSymbol: String

    var body: some View {
        VStack(spacing: 14) {
            HStack {
                Text(title)
                    .font(.headline)
                Spacer()
                Text(display)
                    .font(.headline)
                    .foregroundStyle(.white.opacity(0.62))
                    .monospacedDigit()
            }

            Slider(value: $value, in: range, step: step) {
                Text(title)
            } minimumValueLabel: {
                Image(systemName: minimumSymbol)
            } maximumValueLabel: {
                Image(systemName: maximumSymbol)
            }
            .nativeGlassEffect()
            .padding()
            .frame(maxWidth: 460)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .frame(width: 520)
        .nativeClearGlass(cornerRadius: 28)
    }
}

struct LiquidSearchField: View {
    @Binding var text: String

    var body: some View {
        HStack(spacing: 12) {
                Image(systemName: "magnifyingglass")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white.opacity(0.66))

            TextField("Search glass controls", text: $text)
                    .textFieldStyle(.plain)
                .font(.system(size: 14, weight: .medium))

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.white.opacity(0.48))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 17)
        .frame(height: 54)
        .appleLiquidGlass(cornerRadius: 27, intensity: 0.86)
    }
}

struct FloatingGlassLens: View {
    @Binding var intensity: Double
    @Binding var zoom: Double
    @State private var lensOffset = CGSize(width: 36, height: -10)
    @GestureState private var dragOffset = CGSize.zero

    var body: some View {
        ZStack {
            TimelineView(.animation) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                let lensSize = max(112, min(218, (124 + intensity * 44) * zoom))

                NativeGlassCircle()
                    .frame(width: lensSize, height: lensSize)
                    .overlay {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [
                                        .white.opacity(0.28),
                                        .white.opacity(0.06),
                                        .clear
                                    ],
                                    center: UnitPoint(x: 0.34 + sin(t * 0.5) * 0.06, y: 0.28),
                                    startRadius: 6,
                                    endRadius: 86
                                )
                            )
                            .blendMode(.screen)
                    }
                    .overlay {
                        Circle()
                            .stroke(
                                AngularGradient(
                                    colors: [
                                        .white.opacity(0.82),
                                        .white.opacity(0.18),
                                        .white.opacity(0.46),
                                        .white.opacity(0.12),
                                        .white.opacity(0.82)
                                    ],
                                    center: .center,
                                    angle: .degrees(t * 18)
                                ),
                                lineWidth: 1.6
                            )
                    }
                    .overlay {
                        Circle()
                            .stroke(.white.opacity(0.32), lineWidth: 1)
                            .padding(3)
                    }
                    .shadow(color: .black.opacity(0.22), radius: 26, y: 18)
                    .shadow(color: .white.opacity(0.18), radius: 18, y: -8)
                    .offset(x: lensOffset.width + dragOffset.width, y: lensOffset.height + dragOffset.height)
                    .gesture(
                        DragGesture()
                            .updating($dragOffset) { value, state, _ in
                                state = value.translation
                            }
                            .onEnded { value in
                                withAnimation(.snappy(duration: 0.34, extraBounce: 0.2)) {
                                    lensOffset.width += value.translation.width
                                    lensOffset.height += value.translation.height
                                }
                            }
                    )
                    .animation(.smooth(duration: 0.2), value: intensity)
                    .animation(.smooth(duration: 0.2), value: zoom)
            }
        }
    }
}

struct NativeGlassCircle: View {
    var body: some View {
        if #available(macOS 26.0, *) {
            Circle()
                .fill(.clear)
                .glassEffect(.regular.interactive(), in: Circle())
        } else {
            Circle()
                .fill(.white.opacity(0.10))
        }
    }
}

struct LiquidGlassSceneBackground: View {
    let slideAmount: Double
    let zoomAmount: Double

    var body: some View {
        TimelineView(.animation) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate

            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 0.03, green: 0.032, blue: 0.036),
                        Color(red: 0.11, green: 0.112, blue: 0.12),
                        Color(red: 0.04, green: 0.042, blue: 0.048)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                GridTexture()
                    .opacity(0.22)
                    .scaleEffect(zoomAmount * 0.82)
                    .offset(x: (slideAmount - 0.5) * 90)

                ForEach(0..<9, id: \.self) { index in
                    SharpBackdropCard(
                        index: index,
                        slideAmount: slideAmount,
                        time: time
                    )
                }

                RadialGradient(
                    colors: [.white.opacity(0.10), .clear],
                    center: UnitPoint(x: 0.72 + sin(time * 0.12) * 0.05, y: 0.24),
                    startRadius: 30,
                    endRadius: 520
                )
                .blendMode(.screen)

                RadialGradient(
                    colors: [.black.opacity(0), .black.opacity(0.26)],
                    center: .center,
                    startRadius: 260,
                    endRadius: 760
                )
            }
            .ignoresSafeArea()
        }
    }
}

struct SharpBackdropCard: View {
    let index: Int
    let slideAmount: Double
    let time: TimeInterval

    var body: some View {
        let width = 136 + CGFloat(index % 3) * 54
        let height = 68 + CGFloat(index % 2) * 20
        let x = CGFloat(index) * 86 - 330 + CGFloat(sin(time * 0.16 + Double(index))) * 10 + CGFloat(slideAmount - 0.5) * 110
        let y = CGFloat(index % 4) * 78 - 126 + CGFloat(cos(time * 0.14 + Double(index))) * 8

        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(label)
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                Spacer()
                Text("\(index + 1)")
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 4) {
                ForEach(0..<5, id: \.self) { bar in
                    Capsule()
                        .fill(bar % 2 == 0 ? .white.opacity(0.78) : .white.opacity(0.34))
                        .frame(width: 18 + CGFloat(bar * 7), height: 4)
                }
            }
        }
        .padding(14)
        .frame(width: width, height: height, alignment: .topLeading)
        .background(.white.opacity(index % 2 == 0 ? 0.78 : 0.34), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .foregroundStyle(index % 2 == 0 ? .black.opacity(0.88) : .white.opacity(0.92))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(.white.opacity(index % 2 == 0 ? 0.5 : 0.32), lineWidth: 1)
        }
        .rotationEffect(.degrees(Double(index * 6) - 18))
        .offset(x: x, y: y)
    }

    private var label: String {
        ["TEXT", "GRID", "CARD", "LINE", "VIEW", "DATA", "TYPE", "NODE", "EDGE"][index % 9]
    }
}

struct GridTexture: View {
    var body: some View {
        Canvas { context, size in
            var path = Path()
            let step: CGFloat = 18
            var x: CGFloat = 0
            while x <= size.width {
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: size.height))
                x += step
            }

            var y: CGFloat = 0
            while y <= size.height {
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y))
                y += step
            }

            context.stroke(path, with: .color(.white.opacity(0.24)), lineWidth: 1)
        }
    }
}

struct ControlPanel: View {
    @Binding var selectedSpring: SpringPreset
    @Binding var duration: Double
    @Binding var bounce: Double
    @Binding var snapStrength: Double
    @Binding var viscosity: Double
    @Binding var showSnapGrid: Bool
    let resetAction: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Liquid Glass Lab")
                    .font(.system(size: 26, weight: .semibold, design: .rounded))
                Text("Drag, reorder, tune springs, repeat.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            .padding(.bottom, 6)

            SpringSelector(selectedSpring: $selectedSpring)

            LabSlider(title: "Duration", value: $duration, range: 0.18...1.35, format: "%.2fs")
            LabSlider(title: "Bounce", value: $bounce, range: 0.0...0.82, format: "%.2f")
            LabSlider(title: "Snap", value: $snapStrength, range: 0.2...1.0, format: "%.2f")
            LabSlider(title: "Viscosity", value: $viscosity, range: 0.0...1.0, format: "%.2f")

            Toggle(isOn: $showSnapGrid) {
                Label("Snap grid", systemImage: "scope")
            }
            .toggleStyle(.switch)

            Button(action: resetAction) {
                Label("Reset Playground", systemImage: "arrow.counterclockwise")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)

            Divider()

            VStack(alignment: .leading, spacing: 10) {
                ReferenceRow(symbol: "sparkles", text: "Glass panels use materials, tint, blur, shadows, and highlights.")
                ReferenceRow(symbol: "point.topleft.down.curvedto.point.bottomright.up", text: "Blobs snap to nearby anchors using drag prediction and spring retargeting.")
                ReferenceRow(symbol: "rectangle.3.group.bubble", text: "Bottom chips are a tiny reorderable SwiftUI exercise.")
            }
            .font(.footnote)
            .foregroundStyle(.secondary)

            Spacer(minLength: 0)
        }
        .padding(22)
    }
}

struct SpringSelector: View {
    @Binding var selectedSpring: SpringPreset

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Spring")
                .font(.callout.weight(.medium))

            HStack(spacing: 8) {
                ForEach(SpringPreset.allCases) { preset in
                    Button {
                        withAnimation(.snappy(duration: 0.22, extraBounce: 0.12)) {
                            selectedSpring = preset
                        }
                    } label: {
                        VStack(spacing: 5) {
                            Image(systemName: preset.symbol)
                                .font(.system(size: 17, weight: .semibold))
                                .frame(height: 20)
                            Text(preset.title)
                                .font(.system(size: 12, weight: .semibold))
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 62)
                        .foregroundStyle(selectedSpring == preset ? .white : .secondary)
                        .background {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(selectedSpring == preset ? Color.accentColor.opacity(0.82) : .white.opacity(0.08))
                        }
                        .overlay {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(selectedSpring == preset ? .white.opacity(0.48) : .white.opacity(0.12), lineWidth: 1)
                        }
                        .shadow(color: selectedSpring == preset ? Color.accentColor.opacity(0.28) : .clear, radius: 12, y: 8)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

struct LiquidPlayground: View {
    @Binding var blobs: [LiquidBlob]
    @Binding var chips: [PlaygroundChip]
    @Binding var selectedMode: PlaygroundMode
    let selectedSpring: SpringPreset
    let duration: Double
    let bounce: Double
    let snapStrength: Double
    let viscosity: Double
    let showSnapGrid: Bool

    private let anchors = [
        CGPoint(x: 0.18, y: 0.26),
        CGPoint(x: 0.47, y: 0.22),
        CGPoint(x: 0.76, y: 0.30),
        CGPoint(x: 0.30, y: 0.58),
        CGPoint(x: 0.62, y: 0.62),
        CGPoint(x: 0.84, y: 0.72)
    ]

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let points = anchors.map { CGPoint(x: $0.x * size.width, y: $0.y * size.height) }

            ZStack {
                LabBackground()

                if showSnapGrid {
                    SnapField(points: points)
                        .transition(.opacity)
                }

                LiquidMesh(blobs: blobs, canvasSize: size, viscosity: viscosity)
                    .allowsHitTesting(false)

                ForEach($blobs) { $blob in
                    DraggableGlassBlob(
                        blob: $blob,
                        anchors: points,
                        spring: currentAnimation,
                        snapStrength: snapStrength,
                        isFocused: selectedMode == blob.mode
                    )
                }

                VStack {
                    HStack {
                        GlassStatusBadge(title: selectedSpring.title, subtitle: selectedSpring.note, symbol: selectedSpring.symbol)
                        Spacer()
                        GlassStatusBadge(title: selectedMode.title, subtitle: "active keycap", symbol: selectedMode.symbol)
                    }
                    Spacer()
                    ReorderShelf(chips: $chips, selectedMode: $selectedMode, animation: currentAnimation)
                }
                .padding(24)
            }
            .onAppear { keepInside(size) }
            .onChange(of: size) { _, new in keepInside(new) }
        }
    }

    /// Keeps every keycap fully on the canvas, whatever the window size.
    private func keepInside(_ size: CGSize) {
        guard size.width > 0, size.height > 0 else { return }
        for i in blobs.indices {
            let reach = hypot(blobs[i].size.width, blobs[i].size.height) / 2
            blobs[i].position.x = min(max(blobs[i].position.x, reach), max(reach, size.width - reach))
            blobs[i].position.y = min(max(blobs[i].position.y, reach), max(reach, size.height - reach))
        }
    }

    private var currentAnimation: Animation {
        selectedSpring.animation(duration: duration, bounce: bounce)
    }
}

struct DraggableGlassBlob: View {
    @Binding var blob: LiquidBlob
    let anchors: [CGPoint]
    let spring: Animation
    let snapStrength: Double
    let isFocused: Bool

    @GestureState private var dragOffset = CGSize.zero

    var body: some View {
        KeycapBlob(blob: blob, isPressed: dragOffset != .zero, isFocused: isFocused)
            .frame(width: blob.size.width, height: blob.size.height)
            .rotationEffect(.degrees(blob.rotation + dragOffset.width / 46))
            .scaleEffect(isFocused ? (dragOffset == .zero ? 1.055 : 1.075) : (dragOffset == .zero ? 1 : 1.025))
            .position(x: blob.position.x + dragOffset.width, y: blob.position.y + dragOffset.height)
            .shadow(color: .black.opacity(dragOffset == .zero ? 0.34 : 0.24), radius: 28, x: 0, y: dragOffset == .zero ? 24 : 14)
            .gesture(
                DragGesture(minimumDistance: 1)
                    .updating($dragOffset) { value, state, _ in
                        state = value.translation
                    }
                    .onChanged { value in
                        blob.wobble = min(1, abs(value.translation.width + value.translation.height) / 260)
                    }
                    .onEnded { value in
                        let projected = CGPoint(
                            x: blob.position.x + value.predictedEndTranslation.width * snapStrength,
                            y: blob.position.y + value.predictedEndTranslation.height * snapStrength
                        )
                        let nearest = nearestAnchor(to: projected)
                        withAnimation(spring) {
                            blob.position = nearest
                            blob.rotation += Double(value.translation.width / 18)
                            blob.wobble = 0
                        }
                    }
            )
            .animation(spring, value: dragOffset)
            .accessibilityLabel(blob.name)
    }

    private func nearestAnchor(to point: CGPoint) -> CGPoint {
        anchors.min { lhs, rhs in
            lhs.distance(to: point) < rhs.distance(to: point)
        } ?? point
    }
}

struct KeycapBlob: View {
    let blob: LiquidBlob
    let isPressed: Bool
    let isFocused: Bool

    var body: some View {
        ZStack {
            KeycapShape(wobble: blob.wobble * 0.35)
                .fill(
                    LinearGradient(
                        colors: [
                            blob.shadowColor,
                            blob.shadowColor.opacity(0.86),
                            .black.opacity(0.72)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .offset(x: isPressed ? 3 : 7, y: isPressed ? 6 : 14)
                .blur(radius: isPressed ? 1.4 : 2.4)

            KeycapShape(wobble: blob.wobble)
                .fill(
                    LinearGradient(
                        colors: [
                            blob.highlightColor,
                            blob.tint,
                            blob.baseColor
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay {
                    KeycapShape(wobble: blob.wobble)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    .white.opacity(0.74),
                                    .white.opacity(0.18),
                                    .black.opacity(0.34)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.6
                        )
                }
                .overlay {
                    KeycapShape(wobble: blob.wobble * 0.7)
                        .inset(by: 12)
                        .stroke(.white.opacity(0.16), lineWidth: 1)
                        .blur(radius: 0.2)
                }
                .overlay {
                    // Light falls across the whole cap from the top left, not as a painted-on dash.
                    KeycapShape(wobble: blob.wobble)
                        .fill(
                            RadialGradient(
                                colors: [.white.opacity(0.34), .white.opacity(0.06), .clear],
                                center: UnitPoint(x: 0.22, y: 0.08),
                                startRadius: 0,
                                endRadius: blob.size.width * 0.8
                            )
                        )
                }
                .overlay {
                    Image(systemName: blob.symbol)
                        .font(.system(size: blob.iconSize, weight: .semibold, design: .rounded))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(blob.legendColor)
                        .shadow(color: .white.opacity(0.22), radius: 1, y: -1)
                        .shadow(color: .black.opacity(0.28), radius: 3, y: 2)
                }
                .overlay {
                    if isFocused {
                        KeycapShape(wobble: blob.wobble * 0.4)
                            .stroke(blob.glowColor.opacity(0.82), lineWidth: 3)
                            .blur(radius: 1.2)
                            .padding(-5)
                    }
                }
                .offset(y: isPressed ? 5 : 0)
                .shadow(color: blob.glowColor.opacity(isFocused ? 0.7 : 0.42), radius: isPressed ? 16 : 28, x: 0, y: isPressed ? 10 : 20)
        }
        .animation(.snappy(duration: 0.2, extraBounce: 0.08), value: isPressed)
        .animation(.snappy(duration: 0.24, extraBounce: 0.1), value: isFocused)
    }
}

struct ReorderShelf: View {
    @Binding var chips: [PlaygroundChip]
    @Binding var selectedMode: PlaygroundMode
    let animation: Animation
    @State private var dragging: PlaygroundChip?

    var body: some View {
        HStack(spacing: 12) {
            ForEach(chips) { chip in
                ChipView(
                    chip: chip,
                    isSelected: selectedMode == chip.mode,
                    isDragging: dragging?.id == chip.id
                )
                    .onTapGesture {
                        withAnimation(animation) {
                            selectedMode = chip.mode
                        }
                    }
                    .draggable(chip.id.uuidString) {
                        ChipView(chip: chip, isSelected: true, isDragging: true)
                            .frame(width: 130, height: 54)
                    }
                    .dropDestination(for: String.self) { items, _ in
                        guard let id = items.first.flatMap(UUID.init(uuidString:)),
                              let source = chips.firstIndex(where: { $0.id == id }),
                              let destination = chips.firstIndex(of: chip),
                              source != destination else {
                            dragging = nil
                            return false
                        }

                        withAnimation(animation) {
                            let moved = chips.remove(at: source)
                            chips.insert(moved, at: destination)
                        }
                        dragging = nil
                        return true
                    } isTargeted: { targeted in
                        dragging = targeted ? chip : nil
                    }
            }
        }
        .padding(12)
        .glassSurface(cornerRadius: 22)
    }
}

struct ChipView: View {
    let chip: PlaygroundChip
    let isSelected: Bool
    let isDragging: Bool

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: chip.symbol)
                .font(.system(size: 15, weight: .semibold))
                .frame(width: 20)
            Text(chip.title)
                .font(.system(size: 14, weight: .medium))
                .lineLimit(1)
        }
        .foregroundStyle(isSelected ? .white : .primary)
        .padding(.horizontal, 14)
        .frame(height: 44)
        .background(chip.color.opacity(isSelected ? 0.72 : (isDragging ? 0.36 : 0.18)), in: Capsule())
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .circular)
                .strokeBorder(isSelected ? .white.opacity(0.56) : .white.opacity(0.22), lineWidth: 1)
        }
        .shadow(color: isSelected ? chip.color.opacity(0.28) : .clear, radius: 12, y: 8)
        .scaleEffect(isDragging || isSelected ? 1.04 : 1)
    }
}

struct LiquidMesh: View {
    let blobs: [LiquidBlob]
    let canvasSize: CGSize
    let viscosity: Double

    var body: some View {
        Canvas { context, _ in
            context.addFilter(.blur(radius: 24 + viscosity * 22))

            context.drawLayer { layer in
                for blob in blobs {
                    let rect = CGRect(
                        x: blob.position.x - blob.size.width * 0.62,
                        y: blob.position.y - blob.size.height * 0.58,
                        width: blob.size.width * 1.24,
                        height: blob.size.height * 1.16
                    )
                    layer.fill(
                        Path(ellipseIn: rect),
                        with: .color(blob.glowColor.opacity(0.26 + viscosity * 0.12))
                    )
                }
            }
        }
        .blendMode(.screen)
        .opacity(0.42)
    }
}

struct SnapField: View {
    let points: [CGPoint]

    var body: some View {
        Canvas { context, _ in
            var path = Path()
            for point in points {
                path.move(to: CGPoint(x: point.x - 10, y: point.y))
                path.addLine(to: CGPoint(x: point.x + 10, y: point.y))
                path.move(to: CGPoint(x: point.x, y: point.y - 10))
                path.addLine(to: CGPoint(x: point.x, y: point.y + 10))
            }
            context.stroke(path, with: .color(.white.opacity(0.28)), lineWidth: 1.4)

            for point in points {
                context.fill(
                    Path(ellipseIn: CGRect(x: point.x - 3, y: point.y - 3, width: 6, height: 6)),
                    with: .color(.white.opacity(0.42))
                )
            }
        }
    }
}

struct LabSlider: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let format: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                Spacer()
                Text(String(format: format, value))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            .font(.callout)
            Slider(value: $value, in: range)
        }
    }
}

struct GlassStatusBadge: View {
    let title: String
    let subtitle: String
    let symbol: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .semibold))
                .frame(width: 32, height: 32)
                .background(.white.opacity(0.16), in: Circle())
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .glassSurface(cornerRadius: 18)
    }
}

struct ReferenceRow: View {
    let symbol: String
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: symbol)
                .frame(width: 18)
                .foregroundStyle(.teal)
            Text(text)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

struct LiquidGlassShape: Shape {
    var wobble: Double

    var animatableData: Double {
        get { wobble }
        set { wobble = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        let wobbleX = w * 0.08 * wobble
        let wobbleY = h * 0.1 * wobble

        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY + wobbleY))
        path.addCurve(
            to: CGPoint(x: rect.maxX - wobbleX, y: rect.midY),
            control1: CGPoint(x: rect.maxX - w * 0.18, y: rect.minY - wobbleY),
            control2: CGPoint(x: rect.maxX + wobbleX, y: rect.minY + h * 0.2)
        )
        path.addCurve(
            to: CGPoint(x: rect.midX, y: rect.maxY - wobbleY),
            control1: CGPoint(x: rect.maxX - wobbleX, y: rect.maxY - h * 0.18),
            control2: CGPoint(x: rect.maxX - w * 0.22, y: rect.maxY + wobbleY)
        )
        path.addCurve(
            to: CGPoint(x: rect.minX + wobbleX, y: rect.midY),
            control1: CGPoint(x: rect.minX + w * 0.2, y: rect.maxY + wobbleY),
            control2: CGPoint(x: rect.minX - wobbleX, y: rect.maxY - h * 0.2)
        )
        path.addCurve(
            to: CGPoint(x: rect.midX, y: rect.minY + wobbleY),
            control1: CGPoint(x: rect.minX + wobbleX, y: rect.minY + h * 0.18),
            control2: CGPoint(x: rect.minX + w * 0.22, y: rect.minY - wobbleY)
        )
        return path
    }
}

struct KeycapShape: InsettableShape {
    var wobble: Double
    var insetAmount: CGFloat = 0

    var animatableData: AnimatablePair<Double, CGFloat> {
        get { AnimatablePair(wobble, insetAmount) }
        set {
            wobble = newValue.first
            insetAmount = newValue.second
        }
    }

    func path(in rect: CGRect) -> Path {
        let insetRect = rect.insetBy(dx: insetAmount, dy: insetAmount)
        let w = insetRect.width
        let h = insetRect.height
        let radius = min(w, h) * 0.28
        let wobbleX = w * 0.025 * wobble
        let wobbleY = h * 0.03 * wobble

        var path = Path()
        path.move(to: CGPoint(x: insetRect.minX + radius, y: insetRect.minY + wobbleY))
        path.addLine(to: CGPoint(x: insetRect.maxX - radius, y: insetRect.minY - wobbleY))
        path.addCurve(
            to: CGPoint(x: insetRect.maxX + wobbleX, y: insetRect.minY + radius),
            control1: CGPoint(x: insetRect.maxX - radius * 0.38, y: insetRect.minY - wobbleY),
            control2: CGPoint(x: insetRect.maxX + wobbleX, y: insetRect.minY + radius * 0.28)
        )
        path.addLine(to: CGPoint(x: insetRect.maxX - wobbleX, y: insetRect.maxY - radius))
        path.addCurve(
            to: CGPoint(x: insetRect.maxX - radius, y: insetRect.maxY - wobbleY),
            control1: CGPoint(x: insetRect.maxX - wobbleX, y: insetRect.maxY - radius * 0.28),
            control2: CGPoint(x: insetRect.maxX - radius * 0.38, y: insetRect.maxY - wobbleY)
        )
        path.addLine(to: CGPoint(x: insetRect.minX + radius, y: insetRect.maxY + wobbleY))
        path.addCurve(
            to: CGPoint(x: insetRect.minX - wobbleX, y: insetRect.maxY - radius),
            control1: CGPoint(x: insetRect.minX + radius * 0.38, y: insetRect.maxY + wobbleY),
            control2: CGPoint(x: insetRect.minX - wobbleX, y: insetRect.maxY - radius * 0.28)
        )
        path.addLine(to: CGPoint(x: insetRect.minX + wobbleX, y: insetRect.minY + radius))
        path.addCurve(
            to: CGPoint(x: insetRect.minX + radius, y: insetRect.minY + wobbleY),
            control1: CGPoint(x: insetRect.minX + wobbleX, y: insetRect.minY + radius * 0.28),
            control2: CGPoint(x: insetRect.minX + radius * 0.38, y: insetRect.minY + wobbleY)
        )
        return path
    }

    func inset(by amount: CGFloat) -> some InsettableShape {
        var copy = self
        copy.insetAmount += amount
        return copy
    }
}

struct GlassSurfaceModifier: ViewModifier {
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [.white.opacity(0.42), .white.opacity(0.14), .white.opacity(0.24)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
            .shadow(color: .black.opacity(0.16), radius: 24, y: 16)
    }
}

struct MonochromeGlassModifier: ViewModifier {
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .background(.white.opacity(0.055), in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [
                                .white.opacity(0.46),
                                .white.opacity(0.12),
                                .black.opacity(0.28)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
            .shadow(color: .black.opacity(0.24), radius: 24, y: 16)
    }
}

struct AppleLiquidGlassModifier: ViewModifier {
    let cornerRadius: CGFloat
    let intensity: Double

    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(macOS 26.0, *) {
            content
                .background {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(.clear)
                        .glassEffect(.regular.interactive(), in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                }
                .nativeGlassEdge(cornerRadius: cornerRadius)
        } else {
            content
                .background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                .nativeGlassEdge(cornerRadius: cornerRadius)
        }
    }
}

struct LiquidGlassLightPlayModifier: ViewModifier {
    let cornerRadius: CGFloat
    let intensity: Double

    func body(content: Content) -> some View {
        content
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(
                        RadialGradient(
                            colors: [
                                .white.opacity(0.32 + intensity * 0.12),
                                .white.opacity(0.08),
                                .clear
                            ],
                            center: UnitPoint(x: 0.26, y: 0.10),
                            startRadius: 2,
                            endRadius: cornerRadius * 3.1
                        )
                    )
                    .blendMode(.screen)
            }
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [
                                .white.opacity(0.78),
                                .white.opacity(0.18),
                                .black.opacity(0.18),
                                .white.opacity(0.30)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(.white.opacity(0.16 + intensity * 0.06), lineWidth: 7)
                    .blur(radius: 5)
                    .padding(3)
                    .blendMode(.screen)
            }
            .shadow(color: .black.opacity(0.26), radius: 24, y: 16)
            .shadow(color: .white.opacity(0.08), radius: 16, y: -8)
    }
}

extension View {
    func glassSurface(cornerRadius: CGFloat) -> some View {
        modifier(GlassSurfaceModifier(cornerRadius: cornerRadius))
    }

    func monochromeGlass(cornerRadius: CGFloat) -> some View {
        modifier(MonochromeGlassModifier(cornerRadius: cornerRadius))
    }

    func appleLiquidGlass(cornerRadius: CGFloat, intensity: Double) -> some View {
        modifier(AppleLiquidGlassModifier(cornerRadius: cornerRadius, intensity: intensity))
    }

    func liquidGlassLightPlay(cornerRadius: CGFloat, intensity: Double) -> some View {
        modifier(LiquidGlassLightPlayModifier(cornerRadius: cornerRadius, intensity: intensity))
    }

    @ViewBuilder
    func nativeClearGlass(cornerRadius: CGFloat) -> some View {
        if #available(macOS 26.0, *) {
            self.background {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(.clear)
                    .glassEffect(.regular.interactive(), in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            }
            .nativeGlassEdge(cornerRadius: cornerRadius)
        } else {
            self.background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                .nativeGlassEdge(cornerRadius: cornerRadius)
        }
    }

    @ViewBuilder
    func nativeRegularGlass(cornerRadius: CGFloat) -> some View {
        if #available(macOS 26.0, *) {
            self.glassEffect(.regular, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        } else {
            self.background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        }
    }

    @ViewBuilder
    func nativeGlassEffect() -> some View {
        if #available(macOS 26.0, *) {
            self.glassEffect()
        } else {
            self.background(.ultraThinMaterial)
        }
    }

    @ViewBuilder
    func nativeSidebarGlass() -> some View {
        if #available(macOS 26.0, *) {
            self.glassEffect(.regular, in: Rectangle())
        } else {
            self.background(.ultraThinMaterial)
        }
    }

    func nativeGlassEdge(cornerRadius: CGFloat) -> some View {
        overlay {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(.white.opacity(0.34), lineWidth: 1)
        }
        .overlay {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(.black.opacity(0.12), lineWidth: 1)
                .padding(1)
        }
    }

    @ViewBuilder
    func automaticSearchToolbarBehavior() -> some View {
        if #available(macOS 26.0, *) {
            self.searchToolbarBehavior(.automatic)
        } else {
            self
        }
    }
}

struct LabBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.07, green: 0.08, blue: 0.10),
                    Color(red: 0.10, green: 0.12, blue: 0.14),
                    Color(red: 0.12, green: 0.10, blue: 0.12)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            RadialGradient(
                colors: [
                    Color(red: 0.48, green: 0.62, blue: 0.66).opacity(0.22),
                    Color(red: 0.42, green: 0.28, blue: 0.34).opacity(0.12),
                    .clear
                ],
                center: .bottomTrailing,
                startRadius: 40,
                endRadius: 760
            )
            .blur(radius: 46)
            .opacity(0.8)
        }
        .ignoresSafeArea()
    }
}

enum SpringPreset: String, CaseIterable, Identifiable {
    case smooth
    case snappy
    case bouncy

    var id: String { rawValue }

    var title: String {
        switch self {
        case .smooth: "Smooth"
        case .snappy: "Snappy"
        case .bouncy: "Bouncy"
        }
    }

    var note: String {
        switch self {
        case .smooth: "settled"
        case .snappy: "quick"
        case .bouncy: "playful"
        }
    }

    var symbol: String {
        switch self {
        case .smooth: "water.waves"
        case .snappy: "bolt"
        case .bouncy: "alternatingcurrent"
        }
    }

    func animation(duration: Double, bounce: Double) -> Animation {
        switch self {
        case .smooth:
            .smooth(duration: duration, extraBounce: bounce * 0.25)
        case .snappy:
            .snappy(duration: duration, extraBounce: bounce * 0.55)
        case .bouncy:
            .bouncy(duration: duration, extraBounce: bounce)
        }
    }
}

enum PlaygroundMode: String, CaseIterable, Identifiable {
    case spring
    case snap
    case glass
    case reorder

    var id: String { rawValue }

    var title: String {
        switch self {
        case .spring: "Spring"
        case .snap: "Snap"
        case .glass: "Glass"
        case .reorder: "Reorder"
        }
    }

    var symbol: String {
        switch self {
        case .spring: "point.topleft.down.curvedto.point.bottomright.up"
        case .snap: "scope"
        case .glass: "camera.filters"
        case .reorder: "arrow.up.arrow.down"
        }
    }
}

struct LiquidBlob: Identifiable {
    let id = UUID()
    let name: String
    let mode: PlaygroundMode
    let symbol: String
    let tint: Color
    let highlightColor: Color
    let baseColor: Color
    let shadowColor: Color
    let legendColor: Color
    let glowColor: Color
    let size: CGSize
    let radius: CGFloat
    let iconSize: CGFloat
    var position: CGPoint
    var rotation: Double
    var wobble: Double

    static let samples: [LiquidBlob] = [
        LiquidBlob(
            name: "Slate command keycap",
            mode: .glass,
            symbol: "command",
            tint: Color(red: 0.48, green: 0.66, blue: 0.72),
            highlightColor: Color(red: 0.69, green: 0.82, blue: 0.86),
            baseColor: Color(red: 0.28, green: 0.42, blue: 0.48),
            shadowColor: Color(red: 0.10, green: 0.16, blue: 0.19),
            legendColor: Color(red: 0.92, green: 0.98, blue: 1.0),
            glowColor: Color(red: 0.35, green: 0.78, blue: 0.88),
            size: CGSize(width: 174, height: 144),
            radius: 42,
            iconSize: 42,
            position: CGPoint(x: 220, y: 170),
            rotation: -8,
            wobble: 0
        ),
        LiquidBlob(
            name: "Moss spark keycap",
            mode: .snap,
            symbol: "sparkles",
            tint: Color(red: 0.56, green: 0.68, blue: 0.55),
            highlightColor: Color(red: 0.76, green: 0.84, blue: 0.70),
            baseColor: Color(red: 0.34, green: 0.45, blue: 0.34),
            shadowColor: Color(red: 0.13, green: 0.18, blue: 0.13),
            legendColor: Color(red: 0.96, green: 0.99, blue: 0.90),
            glowColor: Color(red: 0.55, green: 0.82, blue: 0.56),
            size: CGSize(width: 132, height: 154),
            radius: 38,
            iconSize: 36,
            position: CGPoint(x: 520, y: 150),
            rotation: 12,
            wobble: 0
        ),
        LiquidBlob(
            name: "Dusty rose spring keycap",
            mode: .spring,
            symbol: "point.topleft.down.curvedto.point.bottomright.up",
            tint: Color(red: 0.69, green: 0.48, blue: 0.56),
            highlightColor: Color(red: 0.84, green: 0.66, blue: 0.72),
            baseColor: Color(red: 0.45, green: 0.29, blue: 0.36),
            shadowColor: Color(red: 0.19, green: 0.11, blue: 0.15),
            legendColor: Color(red: 1.0, green: 0.93, blue: 0.96),
            glowColor: Color(red: 0.80, green: 0.42, blue: 0.56),
            size: CGSize(width: 186, height: 166),
            radius: 46,
            iconSize: 34,
            position: CGPoint(x: 750, y: 400),
            rotation: 9,
            wobble: 0
        ),
        LiquidBlob(
            name: "Warm gray reorder keycap",
            mode: .reorder,
            symbol: "square.grid.3x3.middle.filled",
            tint: Color(red: 0.66, green: 0.62, blue: 0.52),
            highlightColor: Color(red: 0.84, green: 0.80, blue: 0.68),
            baseColor: Color(red: 0.42, green: 0.38, blue: 0.31),
            shadowColor: Color(red: 0.17, green: 0.15, blue: 0.12),
            legendColor: Color(red: 1.0, green: 0.97, blue: 0.86),
            glowColor: Color(red: 0.82, green: 0.68, blue: 0.38),
            size: CGSize(width: 150, height: 134),
            radius: 36,
            iconSize: 34,
            position: CGPoint(x: 360, y: 420),
            rotation: -16,
            wobble: 0
        )
    ]
}

struct PlaygroundChip: Identifiable, Equatable {
    let id = UUID()
    let mode: PlaygroundMode
    let title: String
    let symbol: String
    let color: Color

    static let samples: [PlaygroundChip] = [
        PlaygroundChip(mode: .spring, title: "Spring", symbol: "point.topleft.down.curvedto.point.bottomright.up", color: Color(red: 0.69, green: 0.48, blue: 0.56)),
        PlaygroundChip(mode: .snap, title: "Snap", symbol: "scope", color: Color(red: 0.56, green: 0.68, blue: 0.55)),
        PlaygroundChip(mode: .glass, title: "Glass", symbol: "camera.filters", color: Color(red: 0.48, green: 0.66, blue: 0.72)),
        PlaygroundChip(mode: .reorder, title: "Reorder", symbol: "arrow.up.arrow.down", color: Color(red: 0.66, green: 0.62, blue: 0.52))
    ]
}

extension CGPoint {
    func distance(to point: CGPoint) -> CGFloat {
        hypot(x - point.x, y - point.y)
    }
}

#Preview("Fit in Xcode", traits: .fixedLayout(width: 820, height: 560)) {
    ContentView()
        .frame(width: 820, height: 560)
}

#Preview("Desktop Window", traits: .fixedLayout(width: 980, height: 680)) {
    ContentView()
        .frame(width: 980, height: 680)
}
