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
    private let gap: CGFloat = 0

    var body: some View {
        HStack(spacing: 8) {
            tabs
                .frame(maxWidth: wide ? 560 : .infinity)
                .padding(.horizontal, 6)
                .background(Am.Card, in: Capsule())
            Press(tr(R.home_new_project), scale: 0.92, action: new) {
                Icon(HomeIcons.shared.Plus, 22, Am.OnAccent)
                    .frame(width: 50, height: 50)
                    .background(mode.accent, in: RoundedRectangle(cornerRadius: 17, style: .continuous))
            }
        }
        .padding(.horizontal, wide ? 18 : 10)
        .padding(.top, 6)
        .padding(.bottom, 4)
    }
    private var tabs: some View {
        HStack(spacing: 4) {
            item(0, R.home_tab_projects, HomeIcons.shared.ProjectsTab, HomeIcons.shared.ProjectsTabOff)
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
                if i == 0 {
                    Image(systemName: active ? "house.fill" : "house").font(.system(size: 20)).foregroundStyle(tint).frame(height: mode.sharpChrome ? 21 : 24)
                } else {
                    Icon(active ? on : off, mode.sharpChrome ? 21 : 24, tint)
                }
                label(i == 0 ? "Home" : tr(name), 11, tint, active ? .semibold : .medium).lineLimit(1).minimumScaleFactor(0.75)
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
            guard let x = drag?.location.x, width > 0 else { return }
            let at = direction == .rightToLeft ? width - x : x
            let next = min(max(Int(at / (width / 3)), 0), 2)
            guard next != page else { return }
            Haptic.tick()
            go(next)
        }
        .onEnded { _ in held = false }
    }
}

struct VeloHero: View {
    let new: () -> Void
    let go: (Int) -> Void
    private var purple: Color { Am.HomeAccent }

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 3) {
                    label("Create something amazing", 15, .white, .bold).lineLimit(1).minimumScaleFactor(0.7)
                    label("Start editing with VeloFx", 12, .white.opacity(0.75), .medium)
                }
                Spacer(minLength: 4)
                Press("New project", scale: 0.96, action: new) {
                    label("New", 13, .black, .semibold)
                        .padding(.horizontal, 16).frame(height: 32)
                        .background(Color.white, in: Capsule())
                }
            }
            .padding(14)
            .background {
                ZStack {
                    Am.Accent
                    LinearGradient(colors: [.black.opacity(0.65), .black.opacity(0.25)], startPoint: .topLeading, endPoint: .bottomTrailing)
                }
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            HStack(spacing: 8) {
                pill("Templates", HomeIcons.shared.TemplatesTabOn, 1)
                pill("Tools", HomeIcons.shared.ToolsTabOn, 2)
            }
        }
        .frame(maxWidth: 620)
    }

    private func pill(_ name: String, _ icon: ImageVector, _ page: Int) -> some View {
        Press(name, scale: 0.97, action: { go(page) }) {
            HStack(spacing: 6) {
                Icon(icon, 15, purple)
                label(name, 12, Am.HomeInk, .medium)
            }
            .frame(maxWidth: .infinity).frame(height: 36)
            .background(Am.Card, in: Capsule())
        }
    }
}
