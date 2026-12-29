import AmApp
import SwiftUI

enum VeloFxLayoutCategory: String, CaseIterable, Identifiable {
    case all
    case easy
    case pro

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: return "All"
        case .easy: return "Easy"
        case .pro: return "Pro"
        }
    }
}

enum VeloFxLayout: String, CaseIterable, Identifiable {
    case velofx
    case capcut
    case aftereffects
    case nodevideo
    case blurrr
    case motion

    var id: String { rawValue }

    var title: String {
        switch self {
        case .velofx: return "VeloFx"
        case .capcut: return "NovaCut"
        case .aftereffects: return "After Effects"
        case .nodevideo: return "Node Video"
        case .blurrr: return "Blurrr"
        case .motion: return "Classic"
        }
    }

    var badge: String {
        switch self {
        case .velofx: return "Studio"
        case .capcut: return "Easy"
        case .aftereffects: return "Pro Dock"
        case .nodevideo: return "Flow"
        case .blurrr: return "Deck"
        case .motion: return "Alight"
        }
    }

    var subtitle: String {
        switch self {
        case .velofx: return "Balanced floating studio & quick bar"
        case .capcut: return "Timeline in middle, bottom toolbar"
        case .aftereffects: return "Side Layers, FX & Props panels"
        case .nodevideo: return "Visual node chain & layer controls"
        case .blurrr: return "Tall rounded deck & floating pill"
        case .motion: return "Original classic motion layout"
        }
    }

    var detail: String {
        switch self {
        case .velofx: return "Clean rounded preview, quick tool dock, and smooth timeline."
        case .capcut: return "Beginner-friendly mobile layout inspired by CapCut & NovaCut."
        case .aftereffects: return "Compact pro header, docked side panels, and tall timeline."
        case .nodevideo: return "Connected layer flow strip above a crisp editing deck."
        case .blurrr: return "Compact stage with extra editing room and quick FX bar."
        case .motion: return "Simple full-width preview, transport, and stacked layers."
        }
    }

    var isPro: Bool { self == .aftereffects || self == .nodevideo }

    var accent: Color {
        switch self {
        case .velofx: return Color(red: 0.22, green: 0.84, blue: 0.95)
        case .capcut: return Color(red: 0.06, green: 0.90, blue: 0.80)
        case .aftereffects: return Color(red: 0.36, green: 0.56, blue: 1.0)
        case .nodevideo: return Color(red: 0.61, green: 0.55, blue: 1.0)
        case .blurrr: return Color(red: 0.64, green: 0.90, blue: 0.21)
        case .motion: return Am.Accent
        }
    }

    var canvas: Color {
        switch self {
        case .velofx: return Color(red: 0.035, green: 0.055, blue: 0.094)
        case .capcut: return Color(red: 0.025, green: 0.031, blue: 0.043)
        case .aftereffects: return Color(red: 0.058, green: 0.062, blue: 0.078)
        case .nodevideo: return Color(red: 0.043, green: 0.047, blue: 0.075)
        case .blurrr: return Color(red: 0.040, green: 0.055, blue: 0.065)
        case .motion: return Am.TopBar
        }
    }

    var surface: Color {
        switch self {
        case .velofx: return Color(red: 0.085, green: 0.118, blue: 0.176)
        case .capcut: return Color(red: 0.078, green: 0.090, blue: 0.114)
        case .aftereffects: return Color(red: 0.098, green: 0.105, blue: 0.128)
        case .nodevideo: return Color(red: 0.082, green: 0.090, blue: 0.137)
        case .blurrr: return Color(red: 0.082, green: 0.105, blue: 0.122)
        case .motion: return Am.Panel
        }
    }

    var topBarHeight: CGFloat {
        switch self {
        case .velofx: return 46
        case .capcut: return 42
        case .aftereffects: return 38
        case .nodevideo: return 38
        case .blurrr: return 42
        case .motion: return 44
        }
    }

    var playBarHeight: CGFloat {
        switch self {
        case .velofx: return 44
        case .capcut: return 44
        case .aftereffects: return 36
        case .nodevideo: return 36
        case .blurrr: return 42
        case .motion: return 46
        }
    }

    var floatingBars: Bool { self == .velofx || self == .blurrr }
    var bottomPlayBar: Bool { self == .capcut || self == .blurrr }
    var roundedTimeline: Bool { self == .velofx || self == .capcut || self == .blurrr }
    var framedStage: Bool { self == .velofx || self == .blurrr || self == .nodevideo || self == .aftereffects }
    var showsQuickDock: Bool { self == .velofx || self == .capcut || self == .blurrr }
    var showsSideInspector: Bool { self == .aftereffects }
    var showsNodeStrip: Bool { self == .nodevideo }
    var showsCompactStatus: Bool { self == .aftereffects || self == .nodevideo }

    var extraTimeline: CGFloat {
        switch self {
        case .velofx: return 8
        case .capcut: return 24
        case .aftereffects: return 34
        case .blurrr: return 28
        case .nodevideo: return 4
        case .motion: return 0
        }
    }

    static func current(_ raw: String) -> VeloFxLayout {
        VeloFxLayout(rawValue: raw) ?? .velofx
    }
}

struct VeloFxLayoutBadge: View {
    let mode: VeloFxLayout
    let action: () -> Void

    var body: some View {
        Button {
            Haptic.tap()
            action()
        } label: {
            HStack(spacing: 5) {
                Image(systemName: "rectangle.3.group")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(mode.accent)
                Text(mode.title)
                    .font(.system(size: 10.5, weight: .semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Image(systemName: "chevron.down")
                    .font(.system(size: 8, weight: .bold))
                    .foregroundStyle(.white.opacity(0.65))
            }
            .padding(.horizontal, 9)
            .padding(.vertical, 5)
            .background(Color.black.opacity(0.58), in: Capsule())
            .overlay(Capsule().strokeBorder(mode.accent.opacity(0.6), lineWidth: 0.9))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Change editor layout, current: \(mode.title)")
    }
}

struct VeloFxLayoutPickerSheet: View {
    @Binding var selected: String
    let close: () -> Void
    @State private var category: VeloFxLayoutCategory = .all
    private let columns = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]

    private var activeLayout: VeloFxLayout { VeloFxLayout.current(selected) }

    private var items: [VeloFxLayout] {
        switch category {
        case .all: return VeloFxLayout.allCases
        case .easy: return VeloFxLayout.allCases.filter { !$0.isPro }
        case .pro: return VeloFxLayout.allCases.filter { $0.isPro }
        }
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.68).ignoresSafeArea().onTapGesture(perform: close)

            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 6) {
                            Image(systemName: "square.grid.2x2.fill")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(activeLayout.accent)
                            Text("Editor Layout")
                                .font(.system(size: 17, weight: .bold))
                                .foregroundStyle(.white)
                        }
                        Text("Rearrange panels, timeline, and toolbars instantly.")
                            .font(.system(size: 11.5))
                            .foregroundStyle(.white.opacity(0.64))
                    }
                    Spacer(minLength: 4)
                    Button(action: close) {
                        Image(systemName: "xmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(.white.opacity(0.85))
                            .frame(width: 30, height: 30)
                            .background(Color.white.opacity(0.1), in: Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Close layout picker")
                }

                HStack(spacing: 8) {
                    ForEach(VeloFxLayoutCategory.allCases) { item in
                        let on = category == item
                        Button {
                            withAnimation(.spring(response: 0.24, dampingFraction: 0.85)) {
                                category = item
                            }
                        } label: {
                            Text(item.title)
                                .font(.system(size: 11.5, weight: .semibold))
                                .foregroundStyle(on ? Color(red: 0.03, green: 0.07, blue: 0.11) : .white.opacity(0.75))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(on ? activeLayout.accent : Color.white.opacity(0.08), in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                    Spacer()
                    Text("Active: \(activeLayout.title)")
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(activeLayout.accent)
                        .lineLimit(1)
                }

                ScrollView(showsIndicators: false) {
                    LazyVGrid(columns: columns, spacing: 10) {
                        ForEach(items) { item in
                            layoutCard(item)
                        }
                    }
                    .padding(.vertical, 2)
                }
                .frame(maxHeight: 420)

                HStack(spacing: 8) {
                    Image(systemName: "info.circle")
                        .font(.system(size: 11))
                        .foregroundStyle(activeLayout.accent)
                    Text(activeLayout.detail)
                        .font(.system(size: 11))
                        .foregroundStyle(.white.opacity(0.72))
                        .lineLimit(2)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(activeLayout.accent.opacity(0.10), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(activeLayout.accent.opacity(0.28), lineWidth: 0.8)
                )
            }
            .padding(16)
            .frame(maxWidth: 440)
            .background(Color(red: 0.055, green: 0.070, blue: 0.110), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.14), lineWidth: 1)
            )
            .padding(16)
        }
        .transition(.opacity.combined(with: .scale(scale: 0.96)))
    }

    private func layoutCard(_ item: VeloFxLayout) -> some View {
        let active = selected == item.rawValue
        return Button {
            Haptic.tap()
            withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) {
                selected = item.rawValue
            }
            close()
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                layoutBlueprint(item)
                    .overlay(alignment: .topLeading) {
                        Text(item.badge)
                            .font(.system(size: 8.5, weight: .bold))
                            .foregroundStyle(active ? Color(red: 0.03, green: 0.07, blue: 0.11) : item.accent)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(active ? item.accent : Color.black.opacity(0.68), in: Capsule())
                            .padding(5)
                    }

                HStack(spacing: 6) {
                    Circle().fill(item.accent).frame(width: 8, height: 8)
                    Text(item.title)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    Spacer(minLength: 2)
                    if active {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 14))
                            .foregroundStyle(item.accent)
                    }
                }

                Text(item.subtitle)
                    .font(.system(size: 10))
                    .foregroundStyle(.white.opacity(0.60))
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.leading)
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(item.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(active ? item.accent : Color.white.opacity(0.10), lineWidth: active ? 1.8 : 0.8)
            )
        }
        .buttonStyle(.plain)
    }

    private func layoutBlueprint(_ item: VeloFxLayout) -> some View {
        VStack(spacing: 3) {
            // Top bar
            RoundedRectangle(cornerRadius: item.floatingBars ? 4 : 1.5)
                .fill(Color.white.opacity(0.24))
                .frame(height: 6)
                .padding(.horizontal, item.floatingBars ? 4 : 0)

            // Main workspace structure differs genuinely per layout
            switch item {
            case .aftereffects:
                HStack(spacing: 3) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(item.accent.opacity(0.24))
                        .overlay(RoundedRectangle(cornerRadius: 2).strokeBorder(item.accent.opacity(0.65), lineWidth: 0.6))
                    VStack(spacing: 2) {
                        RoundedRectangle(cornerRadius: 1.5).fill(item.accent.opacity(0.55)).frame(height: 5)
                        RoundedRectangle(cornerRadius: 1.5).fill(Color.white.opacity(0.18)).frame(height: 5)
                        RoundedRectangle(cornerRadius: 1.5).fill(Color.white.opacity(0.14)).frame(height: 5)
                        Spacer(minLength: 0)
                    }
                    .frame(width: 28)
                    .padding(2)
                    .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 2))
                }
                .frame(height: 26)
                RoundedRectangle(cornerRadius: 1.5).fill(item.accent.opacity(0.55)).frame(height: 4)
                RoundedRectangle(cornerRadius: 2).fill(Color.white.opacity(0.16)).frame(height: 17)

            case .nodevideo:
                RoundedRectangle(cornerRadius: 3)
                    .fill(item.accent.opacity(0.22))
                    .overlay(RoundedRectangle(cornerRadius: 3).strokeBorder(item.accent.opacity(0.65), lineWidth: 0.6))
                    .frame(height: 20)
                    .padding(.horizontal, 2)
                HStack(spacing: 3) {
                    RoundedRectangle(cornerRadius: 2).fill(Color.white.opacity(0.24)).frame(width: 14, height: 9)
                    Rectangle().fill(item.accent.opacity(0.8)).frame(width: 6, height: 1.5)
                    RoundedRectangle(cornerRadius: 2).fill(item.accent.opacity(0.6)).frame(width: 18, height: 9)
                    Rectangle().fill(item.accent.opacity(0.8)).frame(width: 6, height: 1.5)
                    RoundedRectangle(cornerRadius: 2).fill(Color.white.opacity(0.2)).frame(width: 16, height: 9)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 3)
                .frame(height: 12)
                .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 3))
                RoundedRectangle(cornerRadius: 1.5).fill(Color.white.opacity(0.16)).frame(height: 13)

            case .capcut:
                RoundedRectangle(cornerRadius: 2)
                    .fill(item.accent.opacity(0.20))
                    .overlay(RoundedRectangle(cornerRadius: 2).strokeBorder(item.accent.opacity(0.55), lineWidth: 0.6))
                    .frame(height: 22)
                RoundedRectangle(cornerRadius: 3).fill(Color.white.opacity(0.18)).frame(height: 15)
                HStack(spacing: 3) {
                    ForEach(0..<4, id: \.self) { i in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(i == 0 ? item.accent.opacity(0.75) : Color.white.opacity(0.22))
                            .frame(height: 7)
                    }
                }

            case .blurrr:
                RoundedRectangle(cornerRadius: 4)
                    .fill(item.accent.opacity(0.20))
                    .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(item.accent.opacity(0.6), lineWidth: 0.6))
                    .frame(height: 19)
                    .padding(.horizontal, 3)
                RoundedRectangle(cornerRadius: 5).fill(Color.white.opacity(0.16)).frame(height: 20)
                RoundedRectangle(cornerRadius: 4)
                    .fill(item.accent.opacity(0.65))
                    .frame(height: 6)
                    .padding(.horizontal, 8)

            case .velofx:
                RoundedRectangle(cornerRadius: 4)
                    .fill(item.accent.opacity(0.22))
                    .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(item.accent.opacity(0.65), lineWidth: 0.6))
                    .frame(height: 20)
                    .padding(.horizontal, 3)
                RoundedRectangle(cornerRadius: 4)
                    .fill(item.accent.opacity(0.58))
                    .frame(height: 5)
                    .padding(.horizontal, 8)
                RoundedRectangle(cornerRadius: 3).fill(Color.white.opacity(0.16)).frame(height: 12)
                HStack(spacing: 2) {
                    ForEach(0..<5, id: \.self) { i in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(i == 0 ? item.accent.opacity(0.7) : Color.white.opacity(0.18))
                            .frame(height: 6)
                    }
                }
                .padding(.horizontal, 2)

            case .motion:
                RoundedRectangle(cornerRadius: 1)
                    .fill(item.accent.opacity(0.20))
                    .frame(height: 24)
                RoundedRectangle(cornerRadius: 1)
                    .fill(item.accent.opacity(0.50))
                    .frame(height: 6)
                RoundedRectangle(cornerRadius: 1)
                    .fill(Color.white.opacity(0.16))
                    .frame(height: 16)
            }
        }
        .padding(5)
        .frame(height: 64)
        .background(item.canvas, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(Color.white.opacity(0.08), lineWidth: 0.6)
        )
    }
}

struct VeloFxLayoutSettingsCard: View {
    @AppStorage("velofx.editorLayout") private var layoutRaw: String = VeloFxLayout.velofx.rawValue
    @State private var pickerOpen = false

    private var mode: VeloFxLayout { VeloFxLayout.current(layoutRaw) }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 22, style: .continuous)
        Press("Change editor layout", scale: 0.97, action: { pickerOpen = true }) {
            HStack(spacing: 14) {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(mode.accent.opacity(0.16))
                    .frame(width: 40, height: 40)
                    .overlay {
                        Image(systemName: "rectangle.3.group")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(mode.accent)
                    }
                VStack(alignment: .leading, spacing: 2) {
                    label("Editor Layout", 16, Am.HomeInk, .semibold).lineLimit(1)
                    label("\(mode.title) — \(mode.subtitle)", 12.5, Am.HomeDim)
                        .lineLimit(1)
                }
                .wide(.leading)
                Text(mode.badge)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(mode.accent)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(mode.accent.opacity(0.14), in: Capsule())
                SettingsChevron()
            }
            .padding(16)
            .background(Am.Card, in: shape)
            .overlay { shape.strokeBorder(mode.accent.opacity(0.32), lineWidth: 1) }
        }
        .layer(pickerOpen) {
            VeloFxLayoutPickerSheet(selected: $layoutRaw) {
                pickerOpen = false
            }
        }
    }
}

struct VeloFxQuickDock: View {
    let state: EditorState
    let mode: VeloFxLayout
    let openLayouts: () -> Void

    var body: some View {
        let layer = state.selectedLayer
        let hasSelection = layer != nil
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                if hasSelection {
                    dockButton("plus.circle", "Add", tint: mode.accent) {
                        animate { state.addOpen = true }
                    }
                    dockButton("scissors", "Split", tint: .white) {
                        animate { state.split() }
                    }
                    dockButton("sparkles", "FX", tint: mode.accent) {
                        state.playing = false
                        animate { state.panel = .effects; state.effectBrowserOpen = true }
                    }
                    dockButton("arrow.up.and.down.and.arrow.left.and.right", "Move", tint: .white) {
                        animate { state.panel = .movetransform }
                    }
                    dockButton("circle.lefthalf.filled", "Blend", tint: .white) {
                        animate { state.panel = .blending }
                    }
                    dockButton("gauge.with.dots.needle.67percent", "Speed", tint: .white) {
                        animate { state.panel = .speed }
                    }
                    dockButton("square.on.square", "Copy", tint: .white) {
                        animate { state.duplicateChosen() }
                    }
                    dockButton("trash", "Delete", tint: Am.Warning) {
                        animate { state.deleteSelected() }
                    }
                } else {
                    dockButton("plus.circle.fill", "Add", tint: mode.accent, highlight: true) {
                        animate { state.addOpen = true }
                    }
                    dockButton("photo.on.rectangle", "Media", tint: .white) {
                        state.playing = false
                        state.mediaBrowserOpen = true
                    }
                    dockButton("textformat", "Text", tint: .white) {
                        animate { state.addText() }
                    }
                    dockButton("wand.and.stars", "Presets", tint: .white) {
                        state.playing = false
                        state.presetsOpen = true
                    }
                    dockButton("rectangle.3.group", "Layout", tint: mode.accent, action: openLayouts)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
        }
        .frame(height: 54)
        .background(
            mode.canvas.opacity(0.95)
        )
        .overlay(alignment: .top) {
            Rectangle()
                .fill(mode.accent.opacity(mode == .capcut ? 0.25 : 0.16))
                .frame(height: 0.7)
        }
    }

    private func dockButton(_ symbol: String, _ title: String, tint: Color, highlight: Bool = false, action: @escaping () -> Void) -> some View {
        Button {
            Haptic.tap()
            action()
        } label: {
            VStack(spacing: 3) {
                Image(systemName: symbol)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(highlight ? Color(red: 0.03, green: 0.07, blue: 0.11) : tint)
                Text(title)
                    .font(.system(size: 9.5, weight: .semibold))
                    .foregroundStyle(highlight ? Color(red: 0.03, green: 0.07, blue: 0.11) : .white.opacity(0.84))
                    .lineLimit(1)
            }
            .frame(minWidth: 54, height: 42)
            .background(
                highlight ? mode.accent : mode.surface,
                in: RoundedRectangle(cornerRadius: 11, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .strokeBorder(highlight ? Color.clear : Color.white.opacity(0.08), lineWidth: 0.7)
            )
        }
        .buttonStyle(.plain)
    }
}

struct VeloFxCompactStatusBar: View {
    let state: EditorState
    let mode: VeloFxLayout
    let openLayouts: () -> Void
    @Binding var inspectorOpen: Bool

    var body: some View {
        let timeText = HomeScreenKt.duration(ms: state.timeMs)
        let layerCount = state.scene.layers.count
        HStack(spacing: 8) {
            HStack(spacing: 4) {
                Circle().fill(mode.accent).frame(width: 5, height: 5)
                Text(timeText)
                    .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 5, style: .continuous))

            Text("\(state.scene.fps) fps · \(layerCount)L")
                .font(.system(size: 10, weight: .medium, design: .monospaced))
                .foregroundStyle(.white.opacity(0.62))
                .lineLimit(1)

            Spacer(minLength: 4)

            if mode.showsSideInspector {
                Button {
                    Haptic.tap()
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.88)) {
                        inspectorOpen.toggle()
                    }
                } label: {
                    HStack(spacing: 3) {
                        Image(systemName: inspectorOpen ? "sidebar.right" : "sidebar.left")
                            .font(.system(size: 9.5, weight: .semibold))
                        Text(inspectorOpen ? "Hide Panel" : "Panels")
                            .font(.system(size: 9.5, weight: .semibold))
                    }
                    .foregroundStyle(inspectorOpen ? mode.accent : .white.opacity(0.8))
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(mode.accent.opacity(inspectorOpen ? 0.16 : 0.08), in: RoundedRectangle(cornerRadius: 5, style: .continuous))
                }
                .buttonStyle(.plain)
            }

            VeloFxLayoutBadge(mode: mode, action: openLayouts)
        }
        .padding(.horizontal, 8)
        .frame(height: 28)
        .background(mode.surface.opacity(0.92))
        .overlay(alignment: .bottom) {
            Rectangle().fill(mode.accent.opacity(0.28)).frame(height: 0.7)
        }
    }
}

struct VeloFxAeSidePanel: View {
    let state: EditorState
    let mode: VeloFxLayout
    @State private var tab = 0

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 3) {
                tabButton(0, "Layers")
                tabButton(1, "FX")
                tabButton(2, "Props")
            }
            .padding(4)
            .background(Color.black.opacity(0.28))

            Divider().background(mode.accent.opacity(0.22))

            switch tab {
            case 0: layersTab
            case 1: fxTab
            default: propsTab
            }
        }
        .background(mode.surface)
        .overlay(alignment: .leading) {
            Rectangle().fill(mode.accent.opacity(0.32)).frame(width: 1)
        }
    }

    private func tabButton(_ index: Int, _ title: String) -> some View {
        let active = tab == index
        return Button {
            Haptic.tap()
            tab = index
        } label: {
            Text(title)
                .font(.system(size: 9.5, weight: .bold))
                .foregroundStyle(active ? Color(red: 0.03, green: 0.07, blue: 0.11) : .white.opacity(0.68))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 5)
                .background(active ? mode.accent : Color.clear, in: RoundedRectangle(cornerRadius: 5, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var layersTab: some View {
        let layers = Array(state.scene.layers.reversed())
        return VStack(spacing: 0) {
            if layers.isEmpty {
                VStack(spacing: 6) {
                    Image(systemName: "square.stack.3d.up")
                        .font(.system(size: 16))
                        .foregroundStyle(.white.opacity(0.38))
                    Text("No layers")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.white.opacity(0.5))
                    Button {
                        animate { state.addOpen = true }
                    } label: {
                        Text("+ Add")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(mode.accent)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(mode.accent.opacity(0.14), in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 4) {
                        ForEach(layers, id: \.id) { layer in
                            let selected = state.selectedId?.int64Value == layer.id
                            HStack(spacing: 5) {
                                Image(systemName: nodeSymbol(for: layer.kind))
                                    .font(.system(size: 9.5, weight: .semibold))
                                    .foregroundStyle(selected ? mode.accent : .white.opacity(0.62))
                                    .frame(width: 14)
                                Text(layer.shown)
                                    .font(.system(size: 10, weight: selected ? .semibold : .regular))
                                    .foregroundStyle(selected ? .white : .white.opacity(0.76))
                                    .lineLimit(1)
                                Spacer(minLength: 2)
                                Button {
                                    state.toggleHidden(id: layer.id)
                                } label: {
                                    Image(systemName: layer.hidden ? "eye.slash" : "eye")
                                        .font(.system(size: 9))
                                        .foregroundStyle(layer.hidden ? .white.opacity(0.3) : mode.accent.opacity(0.85))
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.horizontal, 6)
                            .padding(.vertical, 6)
                            .background(selected ? mode.accent.opacity(0.18) : Color.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 5, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 5, style: .continuous)
                                    .strokeBorder(selected ? mode.accent.opacity(0.7) : Color.clear, lineWidth: 0.8)
                            )
                            .contentShape(Rectangle())
                            .onTapGesture {
                                Haptic.tap()
                                animate { state.switchLayer(id: layer.id) }
                            }
                        }
                    }
                    .padding(5)
                }
            }
            Divider().background(Color.white.opacity(0.08))
            Button {
                Haptic.tap()
                animate { state.addOpen = true }
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "plus")
                        .font(.system(size: 9.5, weight: .bold))
                    Text("New Layer")
                        .font(.system(size: 9.5, weight: .bold))
                }
                .foregroundStyle(mode.accent)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
            }
            .buttonStyle(.plain)
        }
    }

    private var fxTab: some View {
        let layer = state.selectedLayer
        return ScrollView(showsIndicators: false) {
            VStack(spacing: 6) {
                aeActionRow("sparkles", "Browse FX", accent: true) {
                    state.playing = false
                    state.effectBrowserOpen = true
                }
                aeActionRow("wand.and.stars", "Presets") {
                    state.playing = false
                    state.presetsOpen = true
                }
                aeActionRow("photo.on.rectangle", "Media") {
                    state.playing = false
                    state.mediaBrowserOpen = true
                }
                if let layer {
                    HStack {
                        Text("\(layer.effects.count) FX")
                            .font(.system(size: 9.5, weight: .bold))
                            .foregroundStyle(mode.accent)
                        Spacer()
                        Button("Open") {
                            animate { state.panel = .effects }
                        }
                        .font(.system(size: 9.5, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.85))
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 7)
                    .padding(.vertical, 5)
                    .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 5, style: .continuous))
                } else {
                    Text("Select a layer to stack effects.")
                        .font(.system(size: 9.5))
                        .foregroundStyle(.white.opacity(0.5))
                        .multilineTextAlignment(.center)
                        .padding(.top, 4)
                }
            }
            .padding(6)
        }
    }

    private var propsTab: some View {
        let selected = state.selectedLayer != nil
        return ScrollView(showsIndicators: false) {
            VStack(spacing: 5) {
                if selected {
                    aeActionRow("arrow.up.and.down.and.arrow.left.and.right", "Transform") { animate { state.panel = .movetransform } }
                    aeActionRow("sparkles", "Effects") { animate { state.panel = .effects } }
                    aeActionRow("circle.lefthalf.filled", "Blend") { animate { state.panel = .blending } }
                    aeActionRow("square.dashed", "Border") { animate { state.panel = .bordershadow } }
                    aeActionRow("gauge.with.dots.needle.67percent", "Speed") { animate { state.panel = .speed } }
                    aeActionRow("paintpalette", "Fill") { animate { state.panel = .colorfill } }
                    aeActionRow("crop", "Crop") { animate { state.panel = .crop } }
                } else {
                    Text("Tap a layer on the timeline or Layers tab to edit properties.")
                        .font(.system(size: 9.5))
                        .foregroundStyle(.white.opacity(0.52))
                        .multilineTextAlignment(.center)
                        .padding(8)
                }
            }
            .padding(6)
        }
    }

    private func aeActionRow(_ symbol: String, _ title: String, accent: Bool = false, action: @escaping () -> Void) -> some View {
        Button {
            Haptic.tap()
            action()
        } label: {
            HStack(spacing: 5) {
                Image(systemName: symbol)
                    .font(.system(size: 9.5, weight: .semibold))
                    .foregroundStyle(accent ? mode.accent : .white.opacity(0.75))
                    .frame(width: 14)
                Text(title)
                    .font(.system(size: 9.5, weight: .semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 7)
            .padding(.vertical, 6)
            .background(accent ? mode.accent.opacity(0.14) : Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 5, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .strokeBorder(accent ? mode.accent.opacity(0.45) : Color.clear, lineWidth: 0.7)
            )
        }
        .buttonStyle(.plain)
    }
}

struct VeloFxNodeGraphStrip: View {
    let state: EditorState
    let mode: VeloFxLayout

    var body: some View {
        let layers = Array(state.scene.layers.reversed())
        let selected = state.selectedLayer
        VStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 0) {
                    // Root composition node
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 4) {
                            Image(systemName: "film")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(mode.accent)
                            Text("Root")
                                .font(.system(size: 9.5, weight: .bold))
                                .foregroundStyle(.white)
                        }
                        Text("\(state.scene.fps)fps")
                            .font(.system(size: 8.5, weight: .medium, design: .monospaced))
                            .foregroundStyle(.white.opacity(0.58))
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
                    .background(mode.surface, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).strokeBorder(mode.accent.opacity(0.75), lineWidth: 1))

                    ForEach(layers, id: \.id) { layer in
                        let isOn = state.selectedId?.int64Value == layer.id
                        HStack(spacing: 0) {
                            Rectangle()
                                .fill(isOn ? mode.accent : mode.accent.opacity(0.35))
                                .frame(width: 10, height: 1.5)
                            nodeCard(layer, selected: isOn)
                        }
                    }

                    // Add node connector
                    HStack(spacing: 0) {
                        Rectangle()
                            .fill(Color.white.opacity(0.2))
                            .frame(width: 10, height: 1.5)
                        Button {
                            Haptic.tap()
                            animate { state.addOpen = true }
                        } label: {
                            HStack(spacing: 3) {
                                Image(systemName: "plus")
                                    .font(.system(size: 10, weight: .bold))
                                Text("Node")
                                    .font(.system(size: 9.5, weight: .bold))
                            }
                            .foregroundStyle(mode.accent)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 9)
                            .background(mode.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .strokeBorder(mode.accent.opacity(0.5), style: StrokeStyle(lineWidth: 1, dash: [3, 2]))
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
            }

            if let selected {
                HStack(spacing: 6) {
                    Text(selected.shown)
                        .font(.system(size: 9.5, weight: .semibold))
                        .foregroundStyle(mode.accent)
                        .lineLimit(1)
                    Spacer(minLength: 4)
                    miniChip("Move") { animate { state.panel = .movetransform } }
                    miniChip("FX (\(selected.effects.count))") { animate { state.panel = .effects } }
                    miniChip("Blend") { animate { state.panel = .blending } }
                }
                .padding(.horizontal, 8)
                .padding(.bottom, 5)
            }
        }
        .background(mode.canvas.opacity(0.95))
        .overlay(alignment: .top) { Rectangle().fill(mode.accent.opacity(0.32)).frame(height: 0.8) }
        .overlay(alignment: .bottom) { Rectangle().fill(mode.accent.opacity(0.32)).frame(height: 0.8) }
    }

    private func nodeCard(_ layer: Layer, selected: Bool) -> some View {
        Button {
            Haptic.tap()
            animate { state.switchLayer(id: layer.id) }
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Image(systemName: nodeSymbol(for: layer.kind))
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(selected ? mode.accent : .white.opacity(0.7))
                    Text(layer.shown)
                        .font(.system(size: 9.5, weight: .semibold))
                        .foregroundStyle(layer.hidden ? .white.opacity(0.4) : .white)
                        .lineLimit(1)
                        .frame(maxWidth: 68, alignment: .leading)
                }
                HStack(spacing: 4) {
                    Text("\(layer.effects.count) FX")
                        .font(.system(size: 8.5, weight: .medium))
                        .foregroundStyle(layer.effects.isEmpty ? .white.opacity(0.45) : mode.accent)
                    if layer.hidden {
                        Image(systemName: "eye.slash")
                            .font(.system(size: 8))
                            .foregroundStyle(.white.opacity(0.4))
                    }
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(selected ? mode.accent.opacity(0.20) : mode.surface, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .strokeBorder(selected ? mode.accent : Color.white.opacity(0.14), lineWidth: selected ? 1.4 : 0.7)
            )
        }
        .buttonStyle(.plain)
    }

    private func miniChip(_ title: String, action: @escaping () -> Void) -> some View {
        Button {
            Haptic.tap()
            action()
        } label: {
            Text(title)
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(.white)
                .padding(.horizontal, 7)
                .padding(.vertical, 3)
                .background(mode.surface, in: Capsule())
                .overlay(Capsule().strokeBorder(mode.accent.opacity(0.35), lineWidth: 0.7))
        }
        .buttonStyle(.plain)
    }
}

private func nodeSymbol(for kind: String) -> String {
    switch kind {
    case "text": return "textformat"
    case "audio": return "waveform"
    case "camera": return "video"
    case "shape": return "square.on.circle"
    case "drawing": return "paintbrush"
    case "embedScene": return "rectangle.stack"
    default: return "photo"
    }
}
