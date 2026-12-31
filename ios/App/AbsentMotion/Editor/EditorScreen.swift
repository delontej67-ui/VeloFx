import AmApp
import SwiftUI

struct EditorScreen: View {
    let state: EditorState
    let exit: () -> Void
    @Environment(\.wide) private var wide
    @Environment(\.scenePhase) private var phase

    var body: some View { Hosted(make: { EditorHost(state: state) }, start: { $0.start() }, stop: { $0.stop() }) { editor($0) } }

    private func editor(_ host: EditorHost) -> some View {
        ZStack {
            Am.TopBar.ignoresSafeArea()
            if !typing && !drawing { if desk { DeskEditor(host: host, exit: exit) } else if wide { WideEditor(host: host, exit: leave) } else { VeloPhone(host: host, exit: leave) } }
            EditorDialogs(state: state)
            if desk && state.sourcePick != nil { SourcePickBar(state: state).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous)).frame(maxWidth: 560).padding(16).fill(.bottom) }
            if typing { TextEditor(state: state).background(Am.TopBar.ignoresSafeArea()).transition(.identity).zIndex(1) }
            if drawing { DrawingEditor(state: state).background(Am.TopBar.ignoresSafeArea()).transition(.identity).zIndex(1) }
            ScreenFade(screen: typing ? 1 : drawing ? 2 : 0).ignoresSafeArea().allowsHitTesting(false).accessibilityHidden(true).zIndex(2)
        }
        .onChange(of: phase) { _, now in if now == .background { host.pause() } }
        .onChange(of: state.playing) { _, on in UIApplication.shared.isIdleTimerDisabled = on }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
        .modifier(EditorDrop(host: host))
        .modifier(EditorScreens(state: state, library: host.library))
        .environment(\.library, host.library)
        .environment(\.editorScope, host.scope)
        .environment(\.layoutDirection, .leftToRight)
    }

    private var desk: Bool { DeskLayoutKt.deskLayout }
    private var typing: Bool { !wide && !desk && state.panel == .edittext && state.selected?.kind == "text" }
    private var drawing: Bool { state.drawing.map { !($0 is PointMode) } ?? false }

    private func leave() {
        if state.previewPanelOpen { animate { state.previewPanelOpen = false } } else if !state.stepBack() { exit() }
    }
}

struct VeloFxLayout {
    static let current = VeloFxLayout()
    let title = "VELOFX STUDIO"
    let accent = Color(red: 0.545, green: 0.239, blue: 1.0)
    let canvas = Color(red: 0.020, green: 0.016, blue: 0.031)
    let topBarHeight: CGFloat = 46
    let playBarHeight: CGFloat = 44
    let cardRadius: CGFloat = 22
    let barRadius: CGFloat = 18
    let stageRadius: CGFloat = 8
    let stageHorizontalPadding: CGFloat = 12
    let stageVerticalPadding: CGFloat = 8
    let timelineRadius: CGFloat = 12
    let buttonRadius: CGFloat = 22
    let badgeRadius: CGFloat = 8
    let cardBorderWidth: CGFloat = 1
    let floatingBars = false
    let bottomPlayBar = true
    let roundedTimeline = false
    let framedStage = false
    let sharpChrome = true
    let showPanelHeaderStrip = true
    let prefersFlatHomeBar = true
    let prefersCompactCards = true
    let extraTimeline: CGFloat = 30
    let panelLabel = "TRACK WORKSPACE"
}
struct PhoneEditor: View {
    let host: EditorHost
    let exit: () -> Void
    @Environment(\.tablet) private var tablet
    @State private var naming = false
    @State private var named = false
    @State private var keyboard: CGFloat = 0
    @AppStorage("veloLayout") private var layout = 4
    private var state: EditorState { host.state }
    private var mode: VeloFxLayout { VeloFxLayout.current }

    static func wanted(_ tablet: Bool) -> CGFloat { tablet ? max(280, Room.size.height * 2 / 5) : 280 }
    static func beside(_ size: CGSize) -> Bool { size.width >= 560 && size.height < 480 && size.width > size.height }
    static func lower(_ height: CGFloat, _ tablet: Bool) -> CGFloat { min(wanted(tablet), max(height - 88 - 120, 140)) }

    private func lowerHeight(_ height: CGFloat, _ bottom: CGFloat) -> CGFloat {
        let usual = min(Self.wanted(tablet) + mode.extraTimeline, max(height - 88 - 120, 140))
        if naming || named { return max(usual, keyboard - bottom) }
        return keyboard > 0 && height <= Room.size.height - keyboard ? min(usual, state.addOpen ? 244 : min(max(height - 88 - 200, 110), LowerPanels.height)) : usual
    }

    private func topBarView() -> some View {
        let floating = mode.floatingBars
        let shape = RoundedRectangle(cornerRadius: mode.barRadius, style: .continuous)
        return EditorTopBar(state: state, exit: exit)
            .frame(height: mode.topBarHeight)
            .clipShape(shape)
            .overlay {
                if floating {
                    shape.strokeBorder(mode.accent.opacity(0.32), lineWidth: 0.9)
                } else if mode.sharpChrome {
                    VStack { Spacer(); Rectangle().fill(mode.accent.opacity(0.45)).frame(height: 1) }
                }
            }
            .padding(.horizontal, floating ? 8 : 0)
            .padding(.top, floating ? 4 : 0)
            .padding(.bottom, floating ? 2 : 0)
            .tutorialGuard(any: true)
            .onPreferenceChange(NamingKey.self) { [$naming] on in $naming.wrappedValue = on }
    }

    private func stageView() -> some View {
        let framed = mode.framedStage
        let shape = RoundedRectangle(cornerRadius: mode.stageRadius, style: .continuous)
        return EditorStage(state: state)
            .clipShape(shape)
            .overlay {
                if framed {
                    shape.strokeBorder(mode.accent.opacity(0.34), lineWidth: 1)
                }
            }
            .padding(.horizontal, mode.stageHorizontalPadding)
            .padding(.vertical, mode.stageVerticalPadding)
            .tutorialSpot("preview")
    }

    private func playBarView() -> some View {
        let floating = mode.floatingBars
        let radius: CGFloat = floating ? 22 : 0
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        return PlayBar(state: state)
            .frame(height: mode.playBarHeight)
            .background(mode.floatingBars ? Am.Panel : Am.TimelineBg, in: shape)
            .clipShape(shape)
            .overlay {
                if floating {
                    shape.strokeBorder(mode.accent.opacity(0.4), lineWidth: 1)
                } else if mode.sharpChrome {
                    VStack { Rectangle().fill(mode.accent.opacity(0.5)).frame(height: 1); Spacer() }
                }
            }
            .overlay(alignment: .bottom) {
                LevelMeter(host: host).frame(height: 2.1).allowsHitTesting(false)
            }
            .padding(.horizontal, floating ? 10 : 0)
            .padding(.vertical, 0)
            .padding(.top, 0)
            .padding(.bottom, floating ? 6 : 0)
            .shadow(color: floating ? .black.opacity(0.4) : .clear, radius: floating ? 10 : 0, y: floating ? 3 : 0)
            .tutorialGuard(any: true)
            .tutorialSpot("playbar")
    }

    private func timelineHeaderStrip() -> some View {
        HStack(spacing: 6) {
            Rectangle().fill(mode.accent).frame(width: 3, height: 10)
            Text(mode.panelLabel)
                .font(.system(size: 9.5, weight: .bold))
                .tracking(0.8)
                .foregroundStyle(Am.OnDarkDim)
            Spacer()
            Text(mode.title.uppercased())
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(mode.accent)
        }
        .padding(.horizontal, 10)
        .frame(height: 20)
        .background(Am.Panel)
        .overlay(alignment: .bottom) { Rectangle().fill(Am.Line).frame(height: 0.8) }
    }

    private func timelineDeck(wanted: CGFloat, lower: CGFloat, covered: CGFloat, beside: Bool, bottomInset: CGFloat) -> some View {
        let rounded = mode.roundedTimeline && !beside
        let topShape = UnevenRoundedRectangle(topLeadingRadius: rounded ? mode.timelineRadius : 0, topTrailingRadius: rounded ? mode.timelineRadius : 0, style: .continuous)
        return VStack(spacing: 0) {
            if mode.showPanelHeaderStrip && !beside && VeloStyle.at(layout).header {
                timelineHeaderStrip()
            }
            ScrollView(showsIndicators: false) {
                ZStack {
                    Timeline(state: state, covered: LowerPanels.filled(state) ? covered : 0).unread(state.addOpen)
                    LowerPanels(state: state, library: host.library)
                }
                .frame(height: wanted).environment(\.isScrollEnabled, true)
            }
            .defaultScrollAnchor(.bottom).scrollDisabled(lower >= wanted)
            .frame(maxWidth: .infinity).frame(height: max(lower - (mode.showPanelHeaderStrip && !beside && VeloStyle.at(layout).header ? 20 : 0), 120))
        }
        .clipShape(topShape)
        .overlay(alignment: .top) {
            if rounded {
                Capsule().fill(mode.accent.opacity(0.65)).frame(width: 36, height: 3.5).padding(.top, 5).allowsHitTesting(false)
            } else if mode.sharpChrome && beside {
                Rectangle().fill(mode.accent.opacity(0.45)).frame(height: 1).allowsHitTesting(false)
            }
        }
        .overlay {
            if false {
                topShape.strokeBorder(mode.accent.opacity(0.28), lineWidth: 1).allowsHitTesting(false)
            }
        }
        .background {
            ZStack(alignment: .bottom) {
                TimelineBack(settings: state.settings)
                if LowerPanels.filled(state) { Am.Panel.frame(height: beside ? (state.addOpen ? 244 : covered) + bottomInset : 60).transition(.opacity) }
            }
            .animation(.enter, value: LowerPanels.filled(state)).ignoresSafeArea(edges: [.bottom, .trailing])
        }
        .tutorialSpot("timeline")
    }

    var body: some View {
        GeometryReader { space in
            let size = space.size
            let beside = Self.beside(size)
            let grid = state.frameGridShown && !state.easingOpen, room = grid && !beside ? max(Self.wanted(tablet), min(size.height / 2, size.height - 88 - 120)) : nil
            let normal = room ?? (beside && !tablet ? max(280, size.height) : Self.wanted(tablet) + (!beside ? mode.extraTimeline : 0))
            let base = beside ? size.height : room.map { min($0, max(size.height - 88 - 120, 140)) } ?? lowerHeight(size.height, space.safeAreaInsets.bottom)
            // chosen layouts only change the upright phone view, and give way to the keyboard and frame grid
            let free = !beside && room == nil && keyboard == 0 && !naming && !named
            let style = VeloStyle.at(layout)
            let extra = free ? style.timeline : 0
            let lower: CGFloat = extra >= 0 ? max(base, min(base + extra, size.height - 268)) : max(min(base, 250), base + extra)
            let wanted = max(normal, lower)
            let docked = style.docked && !beside
            let tools = beside || keyboard > 0 || naming || named || state.addOpen ? VeloStyle.Tools.none : style.tools
            let covered = grid ? max(wanted - LowerPanels.strip, LowerPanels.height) : LowerPanels.height
            VStack(spacing: 0) {
                topBarView()
                ZStack(alignment: .bottom) {
                    stageView()
                        .padding(.bottom, docked ? mode.playBarHeight : 0)
                        .padding(.trailing, tools == .rail ? 56 : 0)
                        .overlay(alignment: .topTrailing) {
                            if tools == .rail { VeloEditBar(state: state, vertical: true).frame(width: 56) }
                        }
                    playBarView()
                        .padding(.bottom, docked ? 0 : 8)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                if tools == .middle { VeloEditBar(state: state) }
                timelineDeck(wanted: wanted, lower: lower, covered: covered, beside: beside, bottomInset: space.safeAreaInsets.bottom)
            }
            .animation(.enter, value: layout)
        }
        .ignoresSafeArea(.keyboard, edges: naming || named ? .all : [])
        .onKeyboard { keyboard = $0 }
        .task(id: naming) {
            if !naming { try? await Task.sleep(for: .milliseconds(500)) }
            if !Task.isCancelled { named = naming }
        }
        .background(mode.canvas.ignoresSafeArea())
    }
}

struct EditorStage: View {
    let state: EditorState
    var reserve: CGFloat = 0
    var bare = false

    var body: some View {
        ZStack {
            Preview(state: state, reserve: reserve)
            if let points = state.drawing as? PointMode { PointOverlay(state: state, mode: points) }
        }
        .overlay(alignment: .bottomTrailing) { if !bare { AnimateButton(state: state).padding(.trailing, state.previewPanelOpen ? 55 : 0) } }
        .overlay(alignment: .bottomLeading) { if state.settings.transitionInPreview && !bare { TransitionButton(state: state).padding(12).tutorialSpot("transition") } }
        .overlay(alignment: .bottom) { HistoryNotes(state: state) }
        .overlay(alignment: .trailing) { if state.previewPanelOpen { PreviewModePanel(state: state).tutorialGuard(any: true).transition(.move(edge: .trailing).combined(with: .opacity)) } }
        .animation(.enter, value: state.previewPanelOpen)
        .clipped().background(Am.PreviewBg)
    }
}

struct TimelineBack: View {
    let settings: AppSettings
    var body: some View { Am.TimelineBg }
}

struct LowerPanels: View {
    let state: EditorState
    let library: AddLibrary
    var top = false
    var transitionHere = true
    static let height: CGFloat = 200
    static let strip: CGFloat = 80
    private static let lists: [EditorPanel] = [.camera, .light, .model, .pose, .textures, .adjusttext, .edge]
    @Environment(\.rail) private var rail

    static func filled(_ state: EditorState) -> Bool {
        guard state.sourcePick == nil else { return false }
        return state.drawing is PointMode || state.addOpen || !MultiSelect.shared.active && state.selectedId != nil
    }

    private enum Kind: Hashable { case pick, points, add, multi, button, volume, tools, panel(EditorPanel) }

    private var kind: Kind {
        if state.sourcePick != nil { return .pick }
        if state.drawing is PointMode { return .points }
        if state.addOpen { return .add }
        if MultiSelect.shared.active { return .multi }
        if state.selectedId == nil { return .button }
        if state.panel == .tools { return state.volumeOpen ? .volume : .tools }
        return .panel(state.panel)
    }

    var body: some View {
        let kind = kind
        ZStack(alignment: top ? .top : .bottom) {
            Color.clear.allowsHitTesting(false)
            shown(kind).frame(maxWidth: .infinity, alignment: kind == .button ? .trailing : .center).tutorialGuard(any: true)
                .id(kind).transition(.opacity.combined(with: .offset(y: 8)))
            if let request = state.keypad { ValueKeypad(request: request) { state.keypad = nil }.id(ObjectIdentifier(request)).transition(.opacity) }
        }
        .animation(.enter, value: kind)
        .animation(.fast, value: state.keypad == nil)
    }

    @ViewBuilder private func shown(_ kind: Kind) -> some View {
        switch kind {
        case .pick: SourcePickBar(state: state)
        case .points:
            Group {
                if state.easingOpen && !rail { PhoneFit { EasingPanel(state: state) } } else if let mode = state.drawing as? PointMode { PointPanel(state: state, mode: mode) }
            }
            .frame(height: Self.height).background(Am.Panel).tutorialSpot("panel")
        case .add: AddPopup(state: state, library: library).tutorialSpot("add_panel")
        case .multi: MultiBar(state: state, spread: DeskLayoutKt.deskLayout)
        case .button:
            VStack(alignment: .trailing, spacing: 0) {
                if transitionHere && !state.settings.transitionInPreview { TransitionButton(state: state, fromEnd: true).tutorialSpot("transition").padding(.bottom, -15) }
                AddButton(state: state).tutorialSpot("add")
                VeloBottomTools(state: state)
            }
            .accessibilityElement(children: .contain)
        case .volume: PhoneFit { VolumePanel(state: state) }.frame(height: Self.height).background(Am.Panel).tutorialSpot("panel")
        case .tools: LayerTools(state: state, side: top).frame(height: top ? nil : Self.height).background(Am.Panel).tutorialSpot("tools")
        case .panel(let panel):
            let grid = panel == .frame && state.frameGridShown && (rail || !state.easingOpen)
            VStack(alignment: .leading, spacing: 0) {
                Group { if rail && [.effects, .bordershadow, .blending].contains(panel) { LayerPanel(state: state) } else { PhoneFit { LayerPanel(state: state) } } }
                    .frame(height: tall(panel) || grid ? nil : Self.height).background(Am.Panel).tutorialSpot("panel")
                if rail && !grid && panel == .frame { FrameGridButton(state: state).wide() }
            }
            .padding(.top, grid && !top ? Self.strip : 0)
        }
    }

    private func tall(_ panel: EditorPanel) -> Bool {
        if panel == .spritecontroller { return !state.easingOpen || rail }
        return top && (rail || !state.easingOpen) && ([.blending, .effects, .movetransform].contains(panel) || rail && (panel == .bordershadow || Self.lists.contains(panel)))
    }
}

struct PhoneFit<Inside: View>: View {
    @ViewBuilder let inside: () -> Inside

    var body: some View {
        GeometryReader { space in
            let fit = min(space.size.width / 360, 1)
            inside().frame(width: space.size.width / fit, height: space.size.height / fit, alignment: .top).scaleEffect(fit, anchor: .topLeading).frame(width: space.size.width, height: space.size.height, alignment: .topLeading)
        }
    }
}

struct AddButton: View {
    let state: EditorState

    var body: some View {
        let mode = VeloFxLayout.current
        let shape = RoundedRectangle(cornerRadius: mode.buttonRadius == 999 ? 24 : mode.barRadius + 4, style: .continuous)
        Press(tr(R.add_layer), action: { AddPopup.startTab = 0; animate { state.addOpen = true } }) {
            Group {
                if false || false {
                    Icon(ChromeIcons.shared.Plus, 24, Am.OnAccent)
                        .box(48)
                        .background(Am.Accent, in: shape)
                        .shadow(color: Am.Accent.opacity(0.38), radius: 10, y: 3)
                } else {
                    Icon(ChromeIcons.shared.Plus, 24, Am.Accent)
                        .box(47)
                        .glass(shape, interactive: true)
                        .overlay { shape.strokeBorder(Am.Accent, lineWidth: mode.sharpChrome ? 1.4 : 1.8) }
                }
            }
            .box(73)
        }
        .tutorialGuard()
    }
}

struct AnimateButton: View {
    let state: EditorState
    var small = false
    @State private var open: Set<Int64>?

    var body: some View {
        let shown = state.selected?.canAnimate == true && state.panel == .tools && !state.addOpen && !state.volumeOpen && !MultiSelect.shared.active
        ZStack {
            if shown {
                Press(tr(R.a11y_animate), action: { if let id = state.selectedId?.int64Value { state.playing = false; if small && Tutorial.shared.running && state.projectId == state.settings.tutorialProject { state.tutorialAnimation = KotlinLong(value: id) } else { open = [id] } } }) {
                    Icon(PanelIcons.shared.Animate, small ? 18 : 24, Am.Accent).box(small ? 30 : 48).darkGlass(Circle(), interactive: true).overlay { Circle().strokeBorder(Am.Accent, lineWidth: 1.8) }
                }
                .tutorialSpot("animate").tutorialGuard().padding(small ? 0 : 12).transition(.scale(scale: 0.6).combined(with: .opacity))
            }
        }
        .animation(.enter, value: shown)
        .layer(open) { ids in AnimationSheet(state: state, ids: ids) { open = nil } }
        .layer(small ? state.tutorialAnimation : nil) { id in
            let close = { state.tutorialAnimation = nil }
            AnimationSheet(state: state, ids: [id.int64Value], onPick: close, close: close)
        }
    }
}

struct TransitionButton: View {
    let state: EditorState
    var compact = false
    var small = false
    var fromEnd = false
    @State private var open: [KotlinPair<KotlinLong, KotlinLong>]?
    @GestureState private var drag: CGFloat = 0

    var body: some View {
        let hidden = state.playing || state.transitionButtonDismissed || state.selectedId != nil || state.addOpen || MultiSelect.shared.active
        let cut = hidden ? nil : state.scene.cutAt(timeMs: state.timeMs)
        ZStack {
            if let cut, let a = cut.first as? Layer, let b = cut.second as? Layer {
                Press(tr(R.transition_title), action: { open = [KotlinPair(first: KotlinLong(value: a.id), second: KotlinLong(value: b.id))] }) {
                    Icon(ChromeIcons.shared.Transition, small ? 16 : compact ? 18 : 22).box(small ? 30 : compact ? 38 : 47).darkGlass(Circle(), interactive: true).overlay { Circle().strokeBorder(Am.OnDark, lineWidth: 1.8) }.box(small ? 32 : compact ? 46 : 73)
                }
                .offset(x: fromEnd ? max(drag, 0) : min(drag, 0))
                .simultaneousGesture(DragGesture(minimumDistance: 8).updating($drag) { g, now, _ in now = g.translation.width }.onEnded { g in
                    if (fromEnd ? g.translation.width : -g.translation.width) >= 24 { state.transitionButtonDismissed = true }
                })
                .accessibilityAction(named: tr(R.transition_hide)) { state.transitionButtonDismissed = true }
                .tutorialGuard().transition(.opacity)
            }
        }
        .animation(.enter, value: cut == nil)
        .layer(open) { pairs in TransitionSheet(state: state, pairs: pairs) { open = nil } }
    }
}

private struct EditorDialogs: View {
    let state: EditorState

    var body: some View {
        Color.clear.allowsHitTesting(false)
            .layer(state.easingHint) {
                AppDialog(cancel: { state.easingHint = false }, title: { Text(verbatim: tr(state.easingBetween ? R.easing_between_title : R.add_keyframes_first)) }, content: {
                    Text(verbatim: state.easingElsewhere.map { tr(R.easing_keys_elsewhere, tr($0.int32Value)) } ?? tr(state.easingBetween ? R.easing_between_text : R.easing_needs_at_least_two_keyframes))
                }, buttons: { DialogPill(tr(R.ok)) { state.easingHint = false } })
            }
            .layer(state.ungroupAsk) {
                AppDialog(cancel: { state.ungroupAsk = false }, title: { EmptyView() }, content: { Text(verbatim: tr(state.scene.ungroupQuestion(id: state.selectedId))) }, buttons: {
                    DialogPill(tr(R.cancel), primary: false, editor: true) { state.ungroupAsk = false }
                    DialogPill(tr(R.layer_tool_ungroup)) { state.ungroupAsk = false; state.ungroupSelected() }
                })
            }
            .layer(state.pointsAsk) { go in
                AppDialog(cancel: { state.pointsAsk = nil }, title: { EmptyView() }, content: { Text(verbatim: tr(R.shape_points_lose_animation)) }, buttons: {
                    DialogPill(tr(R.cancel), primary: false, editor: true) { state.pointsAsk = nil }
                    DialogPill(tr(R.action_continue)) { state.pointsAsk = nil; go() }
                })
            }
    }
}

struct Slide<Inside: View>: View {
    let open: Bool
    var covered = false
    var card = false
    @ViewBuilder let inside: () -> Inside

    var body: some View {
        ZStack {
            if open {
                inside().background { if !card { Am.HomeBg.ignoresSafeArea() } }.modalPage(!covered).unread(covered).modifier(Arrive(card: card)).transition(.asymmetric(insertion: .identity, removal: card ? .opacity : .move(edge: .trailing)))
            }
        }
        .animation(card ? .enter : open ? .slide : .timingCurve(0.4, 0, 1, 1, duration: 0.26), value: open)
    }
}

private struct Arrive: ViewModifier {
    let card: Bool
    @State private var here = false
    @Environment(\.layoutDirection) private var direction

    func body(content: Content) -> some View {
        content.geometryGroup().visualEffect { [here, card, way = direction == .rightToLeft ? -1.0 : 1] view, space in
            view.opacity(here || !card ? 1 : 0).offset(x: here || card ? 0 : space.size.width * way)
        }
        .onAppear { DispatchQueue.main.async { withAnimation(card ? .enter : .slide) { here = true } } }
    }
}

private struct EditorScreens: ViewModifier {
    let state: EditorState
    let library: AddLibrary
    @Environment(\.tablet) private var tablet
    @Environment(\.wide) private var wide

    func body(content: Content) -> some View {
        content
            .unread(state.effectBrowserOpen || state.presetsOpen || state.mediaBrowserOpen || state.toolOpen != 0 || state.userTool != nil)
            .overlay { Slide(open: state.effectBrowserOpen, covered: state.splitLayer != nil || state.smoothSlowmoLayer != nil, card: tablet || wide || DeskLayoutKt.deskLayout) { EffectBrowser(state: state) } }
            .overlay { Slide(open: state.presetsOpen) { PresetScreen(state: state) } }
            .overlay { Slide(open: state.mediaBrowserOpen) { MediaBrowser(state: state, library: library) } }
            .overlay { Slide(open: state.toolOpen != 0 || state.userTool != nil, card: tablet) { EditorTools(state: state) } }
            .overlay { EditorHosts(state: state) }
            .overlay { Slide(open: state.cutoutFix != nil) { if let id = state.cutoutFix { CutoutFixHost(state: state, id: id.int64Value) } } }
            .layer(state.quickEffectsOpen) { QuickEffectsPalette(state: state) { state.quickEffectsOpen = false } }
            .layer(state.beatMarkersOpen ? state.selectedLayer : nil) { layer in if layer.soundUri != nil { BeatMarkerSheet(state: state, layer: layer) { state.beatMarkersOpen = false } } }
            .layer(state.beatLinkOpen ? state.selectedLayer : nil) { layer in if layer.soundUri != nil { BeatLinkSheet(state: state, layer: layer) { state.beatLinkOpen = false } } }
            .layer(state.reframeOpen ? state.selectedLayer : nil) { layer in ReframeSheet(state: state, layer: layer) { state.reframeOpen = false } }
            .layer(state.midiMarkersOpen) { MidiMarkersDialog(state: state) { state.midiMarkersOpen = false } }
            .layer(state.soundTrackPick) { pick in SoundTracksDialog(pick: pick) }
            .layer(state.fullColor) { color in FullColorPicker(state: state.captionsOpen ? nil : state, settings: state.settings, color: color) { state.endGesture(); state.fullColor = nil } }
            .layer(state.cameraOpen) { EditorCamera(state: state) }
            .layer(state.captionsOpen) { CaptionsSheet(state: state) { state.captionsOpen = false } }
            .layer(state.recordOpen) { RecordSheet(state: state) { state.recordOpen = false } }
            .layer(state.enhanceCompare) { images in EnhanceCompareSheet(images: images) { state.enhanceCompare = nil } }
    }
}

private struct EditorHosts: View {
    let state: EditorState

    var body: some View {
        ZStack(alignment: .top) {
            Color.clear.allowsHitTesting(false)
            if let id = state.splitLayer { SplitLayersHost(state: state, id: id.int64Value) }
            if let id = state.smoothSlowmoLayer { SmoothSlowmoHost(state: state, id: id.int64Value) }
            if state.userPanel != nil { UserToolPanel(state: state) }
            if !state.lookOnly { StylePasteHost(state: state) }
            MissingMediaCheck(state: state)
            LiveEditorLink(state: state)
        }
    }
}

private struct LibraryKey: EnvironmentKey { static let defaultValue: AddLibrary? = nil }
private struct ScopeKey: EnvironmentKey { static let defaultValue: Kotlinx_coroutines_coreCoroutineScope? = nil }

extension EnvironmentValues {
    var library: AddLibrary? { get { self[LibraryKey.self] } set { self[LibraryKey.self] = newValue } }
    var editorScope: Kotlinx_coroutines_coreCoroutineScope? { get { self[ScopeKey.self] } set { self[ScopeKey.self] = newValue } }
}

struct VeloEditBar: View {
    let state: EditorState
    var vertical = false

    var body: some View {
        let stack = vertical ? AnyLayout(VStackLayout(spacing: 0)) : AnyLayout(HStackLayout(spacing: 0))
        stack {
            item("Media", "photo") { open(1) }
            item("Audio", "music.note") { open(2) }
            item("Text", "textformat") { state.addText() }
            item("Shapes", "square.on.circle") { open(0) }
            item("Templates", "rectangle.3.group") { open(4) }
        }
        .frame(maxWidth: .infinity).frame(height: vertical ? 220 : 46)
        .background(Am.Panel)
    }

    private func open(_ tab: Int) {
        AddPopup.startTab = tab
        animate { state.addOpen = true }
    }

    private func item(_ name: String, _ icon: String, action: @escaping () -> Void) -> some View {
        Press(name, scale: 0.92, action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon).font(.system(size: 16)).foregroundStyle(Am.HomeInk).frame(height: 19)
                label(name, 11, Am.HomeInk, .medium).lineLimit(1)
            }
            .frame(maxWidth: .infinity).frame(height: vertical ? 44 : 46)
        }
    }
}

struct VeloLayoutMenu: View {
    @AppStorage("veloLayout") private var layout = 4
    var body: some View {
        Menu {
            Picker("Layout", selection: $layout) {
                ForEach(VeloStyle.all.indices, id: \.self) { i in Text(verbatim: VeloStyle.all[i].name).tag(i) }
            }
        } label: {
            Image(systemName: "rectangle.split.1x2").font(.system(size: 18)).foregroundStyle(Am.OnDark).frame(width: 36, height: 40)
        }
        .accessibilityLabel("Layout")
    }
}

struct VeloStyle {
    enum Tools { case bottom, middle, rail, none }
    let name: String
    var timeline: CGFloat = 0
    var docked = false
    var tools = Tools.bottom
    var header = true

    // the order is saved on the phone, so only add new ones at the end
    static let all: [VeloStyle] = [
        VeloStyle(name: "VeloFx"),
        VeloStyle(name: "Blurrr style", timeline: 60, docked: true, header: false),
        VeloStyle(name: "Big preview", timeline: -100),
        VeloStyle(name: "Big timeline", timeline: 150),
        VeloStyle(name: "CapCut style", timeline: -40, docked: true, header: false),
        VeloStyle(name: "Alight Motion style", timeline: 90, docked: true, tools: .none, header: false),
        VeloStyle(name: "Node Video style", timeline: 100, docked: true, tools: .middle, header: false),
        VeloStyle(name: "KineMaster style", timeline: 40, tools: .rail, header: false),
        VeloStyle(name: "VN style", timeline: 30, docked: true),
        VeloStyle(name: "After Effects style (sideways)", timeline: 80, docked: true),
    ]

    static func at(_ i: Int) -> VeloStyle { all.indices.contains(i) ? all[i] : all[0] }
}

struct VeloBottomTools: View {
    let state: EditorState
    @AppStorage("veloLayout") private var layout = 4

    var body: some View {
        if VeloStyle.at(layout).tools == .bottom { VeloEditBar(state: state) }
    }
}

struct VeloPhone: View {
    let host: EditorHost
    let exit: () -> Void
    @AppStorage("veloLayout") private var layout = 4
    @Environment(\.verticalSizeClass) private var vertical

    var body: some View {
        Group {
            if layout == 9 && vertical == .compact {
                // the desktop editor, drawn large and then shrunk to fit a sideways phone
                GeometryReader { space in
                    let scale = min(space.size.width / 1180, 1)
                    DeskEditor(host: host, exit: exit)
                        .frame(width: space.size.width / scale, height: space.size.height / scale)
                        .scaleEffect(scale, anchor: .topLeading)
                        .frame(width: space.size.width, height: space.size.height, alignment: .topLeading)
                }
                .overlay(alignment: .bottomTrailing) {
                    VeloLayoutMenu().background(Am.Panel, in: Circle()).padding(6)
                }
                .background(Am.TopBar.ignoresSafeArea())
            } else {
                PhoneEditor(host: host, exit: exit)
            }
        }
        .onChange(of: layout, initial: true) { Orientation.refresh() }
    }
}
