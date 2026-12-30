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
    private let gap: CGFloat = 64

    var body: some View {
        ZStack(alignment: .top) {
            tabs
                .frame(maxWidth: wide ? 620 : .infinity)
                .padding(.horizontal, 8)
                .background(Am.Card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            Press(tr(R.home_new_project), scale: 0.92, action: new) {
                Icon(HomeIcons.shared.Plus, 26, Am.OnAccent)
                    .frame(width: 58, height: 58)
                    .background(mode.accent, in: Circle())
                    .shadow(color: mode.accent.opacity(0.6), radius: 10, y: 3)
            }
            .offset(y: -18)
        }
        .padding(.horizontal, wide ? 18 : 12)
        .padding(.top, 20)
        .padding(.bottom, 4)
    }
    private var tabs: some View {
        HStack(spacing: 4) {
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
        let tint = active ? Am.HomeAccent : Am.HomeDim
        let indicator = RoundedRectangle(cornerRadius: mode.sharpChrome ? 6 : 24, style: .continuous)
        return Press(scale: 0.92, action: { if page != i { Haptic.tick() }; go(i) }) {
            VStack(spacing: 3) {
                Icon(active ? on : off, mode.sharpChrome ? 21 : 24, tint)
                label(tr(name), 11, tint, active ? .semibold : .medium).lineLimit(1).minimumScaleFactor(0.75)
            }
            .padding(.horizontal, 2).fill()
            .background { indicator.fill((active ? Am.HomeAccent : Am.Navy).opacity(active ? (held ? 0.2 : 0.08) : 0)).padding(4) }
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

struct VeloHero: View {
    let new: () -> Void
    let go: (Int) -> Void
    private let purple = Color(red: 0.545, green: 0.239, blue: 1.0)

    var body: some View {
        VStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 6) {
                label("Create something amazing", 19, .white, .bold)
                label("Start editing with VeloFx", 13, .white.opacity(0.75), .medium)
                Press("New project", scale: 0.97, action: new) {
                    label("New project", 14, .black, .semibold)
                        .padding(.horizontal, 20).frame(height: 42)
                        .background(Color.white, in: Capsule())
                }
                .padding(.top, 8)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                ZStack(alignment: .trailing) {
                    LinearGradient(colors: [Color(red: 0.16, green: 0.06, blue: 0.36), Color(red: 0.36, green: 0.12, blue: 0.77)], startPoint: .leading, endPoint: .trailing)
                    Ellipse().fill(purple.opacity(0.55)).frame(width: 70, height: 200).rotationEffect(.degrees(35)).offset(x: -20, y: 30)
                    Ellipse().fill(purple.opacity(0.4)).frame(width: 45, height: 180).rotationEffect(.degrees(-25)).offset(x: -80, y: 50)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            HStack(spacing: 10) {
                tile("Templates", HomeIcons.shared.TemplatesTabOn, 1)
                tile("Tools", HomeIcons.shared.ToolsTabOn, 2)
            }
        }
        .frame(maxWidth: 620)
    }

    private func tile(_ name: String, _ icon: ImageVector, _ page: Int) -> some View {
        Press(name, scale: 0.97, action: { go(page) }) {
            HStack(spacing: 10) {
                Icon(icon, 20, purple)
                label(name, 14, Am.HomeInk, .medium)
            }
            .frame(maxWidth: .infinity).frame(height: 52)
            .background(Am.Card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }
}
