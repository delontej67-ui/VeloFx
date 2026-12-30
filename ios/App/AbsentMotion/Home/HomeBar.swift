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
    private var mode: VeloFxLayout { VeloFxLayout.current }
    private var accentTint: Color { mode.accent }
    private var flatBar: Bool { !classic }
    private let gap: CGFloat = 64

    var body: some View {
        let plusShape = RoundedRectangle(cornerRadius: mode.buttonRadius == 999 ? 18 : max(mode.barRadius + 2, 8), style: .continuous)
        VStack(spacing: 8) {
            tabs
                .frame(maxWidth: wide ? 620 : .infinity)
                .padding(.horizontal, 8)
                .frame(height: 54)
                .background(Am.Card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(mode.sharpChrome ? mode.accent.opacity(0.3) : Am.HomeLine, lineWidth: 1)
                }
            Press(tr(R.home_new_project), scale: 0.97, action: new) {
                HStack(spacing: 9) {
                    Icon(HomeIcons.shared.Plus, 19, Am.OnAccent)
                    label(tr(R.home_new_project), 14, Am.OnAccent, .semibold)
                    Spacer()
                    Icon(HomeIcons.shared.ProjectsTab, 17, Am.OnAccent.opacity(0.85))
                }
                .padding(.horizontal, 16)
                .frame(maxWidth: wide ? 620 : .infinity)
                .frame(height: 44)
                .background(accentTint, in: plusShape)
                .shadow(color: accentTint.opacity(0.18), radius: 7, y: 2)
            }
        }
        .padding(.horizontal, wide ? 18 : 12)
        .padding(.top, 8)
        .padding(.bottom, 6)
        .background(Am.HomeBg)
    }
    private var tabs: some View {
        HStack(spacing: 4) {
            item(0, R.home_tab_projects, HomeIcons.shared.ProjectsTab, HomeIcons.shared.ProjectsTabOff)
            item(3, R.home_tab_community, HomeIcons.shared.CommunityTabOn, HomeIcons.shared.CommunityTab)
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