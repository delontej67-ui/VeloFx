import AmApp
import SwiftUI

struct HomeBar: View {
    let page: Int
    let wide: Bool
    let classic: Bool
    let new: () -> Void
    let go: (Int) -> Void
    @State private var held = false
    @State private var width: CGFloat = 1
    @Environment(\.layoutDirection) private var direction
    private var mode: VeloFxLayout { VeloFxLayoutStore.shared.current }
    private var accentTint: Color { mode.accent }
    private var flatBar: Bool { classic || mode.prefersFlatHomeBar }
    private let gap: CGFloat = 64

    var body: some View {
        let plusShape = RoundedRectangle(cornerRadius: mode.buttonRadius == 999 ? 28 : max(mode.barRadius + 2, 6), style: .continuous)
        if flatBar {
            ZStack(alignment: .top) {
                tabs.frame(maxWidth: wide ? 600 : .infinity).padding(.top, 6).frame(maxWidth: .infinity)
                    .background {
                        Rectangle().fill(Am.Card)
                            .overlay(alignment: .top) { Rectangle().fill(mode.sharpChrome ? mode.accent.opacity(0.45) : Am.HomeLine).frame(height: 0.9) }
                            .shadow(color: .black.opacity(mode.sharpChrome ? 0 : 0.25), radius: 7, y: 1)
                            .ignoresSafeArea()
                    }
                    .padding(.top, mode.sharpChrome ? 12 : 16)
                Press(tr(R.home_new_project), scale: 0.9, action: new) {
                    Icon(HomeIcons.shared.Plus, 24, Am.OnAccent).box(mode.sharpChrome ? 50 : 54).background(accentTint, in: plusShape).shadow(color: accentTint.opacity(mode.sharpChrome ? 0.25 : 0.45), radius: 9, y: 4)
                }
            }
        } else {
            let barShape = RoundedRectangle(cornerRadius: mode == .blurrr ? 26 : 31, style: .continuous)
            ZStack {
                tabs.glass(barShape)
                    .overlay { if mode == .blurrr { barShape.strokeBorder(accentTint.opacity(0.28), lineWidth: 1) } }
                Press(tr(R.home_new_project), scale: 0.9, action: new) {
                    Group {
                        if mode == .blurrr {
                            Icon(HomeIcons.shared.Plus, 24, Am.OnAccent).box(56).background(accentTint, in: plusShape).shadow(color: accentTint.opacity(0.45), radius: 12, y: 3)
                        } else {
                            Icon(HomeIcons.shared.Plus, 24, Am.OnAccent).box(56).glass(plusShape, tint: accentTint, interactive: true)
                        }
                    }
                }
            }
            .frame(maxWidth: wide ? 600 : 460).padding(.horizontal, 14).padding(.bottom, 4)
        }
    }

    private var tabs: some View {
        HStack(spacing: 0) {
            item(0, R.home_tab_projects, HomeIcons.shared.ProjectsTab, HomeIcons.shared.ProjectsTabOff)
            item(3, R.home_tab_community, HomeIcons.shared.CommunityTabOn, HomeIcons.shared.CommunityTab)
            Color.clear.frame(width: gap)
            item(1, R.home_tab_templates, HomeIcons.shared.TemplatesTabOn, HomeIcons.shared.TemplatesTab)
            item(2, R.home_tab_tools, HomeIcons.shared.ToolsTabOn, HomeIcons.shared.ToolsTab)
        }
        .frame(height: mode.sharpChrome ? 56 : 62).onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
        .contentShape(Rectangle()).simultaneousGesture(slide)
    }

    private func item(_ i: Int, _ name: Int32, _ on: ImageVector, _ off: ImageVector) -> some View {
        let active = page == i
        let tint = active && !flatBar ? Am.HomeAccent : active && mode.prefersFlatHomeBar ? Am.HomeAccent : Am.Navy
        let indicator = RoundedRectangle(cornerRadius: mode.sharpChrome ? 6 : 24, style: .continuous)
        return Press(scale: 0.92, action: { if page != i { Haptic.tick() }; go(i) }) {
            VStack(spacing: 3) {
                Icon(active ? on : off, mode.sharpChrome ? 21 : 24, tint)
                label(tr(name), flatBar ? 11 : 10.5, tint, active ? .semibold : .medium).lineLimit(1).minimumScaleFactor(0.75)
            }
            .padding(.horizontal, 2).fill()
            .background { indicator.fill((active ? Am.HomeAccent : Am.Navy).opacity(active ? (held ? 0.2 : flatBar ? 0.08 : 0.12) : 0)).padding(4) }
        }
        .accessibilityLabel(tr(name)).accessibilityAddTraits(active ? .isSelected : [])
    }

    private var slide: some Gesture {
        LongPressGesture(minimumDuration: 0.4).sequenced(before: DragGesture(minimumDistance: 0)).onChanged { value in
            guard case .second(true, let drag) = value else { return }
            if !held { held = true; Haptic.hold() }
            guard let x = drag?.location.x, let next = BarSlide.shared.tab(x: Float(x), width: Float(width), gap: Float(gap), tools: true, rtl: direction == .rightToLeft), next.intValue != page else { return }
            Haptic.tick()
            go(next.intValue)
        }
        .onEnded { _ in held = false }
    }
}