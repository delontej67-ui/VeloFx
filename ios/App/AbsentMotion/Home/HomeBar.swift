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
    @AppStorage("velofx.editorLayout") private var layoutRaw: String = VeloFxLayout.velofx.rawValue
    private var accentTint: Color { VeloFxLayout.current(layoutRaw).accent }
    private let gap: CGFloat = 68

    var body: some View {
        if classic {
            ZStack(alignment: .top) {
                tabs.frame(maxWidth: wide ? 600 : .infinity).padding(.top, 6).frame(maxWidth: .infinity)
                    .background { Rectangle().fill(Am.Card).shadow(color: .black.opacity(0.24), radius: 8, y: 1).ignoresSafeArea() }
                    .padding(.top, 16)
                Press(tr(R.home_new_project), scale: 0.9, action: new) {
                    Icon(HomeIcons.shared.Plus, 24, Am.OnAccent).box(56).background(accentTint, in: Circle()).shadow(color: accentTint.opacity(0.45), radius: 10, y: 4)
                }
            }
        } else {
            ZStack {
                tabs
                    .padding(.horizontal, 6)
                    .background(Am.Card.opacity(0.92), in: Capsule())
                    .overlay { Capsule().strokeBorder(Am.HomeLine.opacity(0.75), lineWidth: 1) }
                    .shadow(color: .black.opacity(0.32), radius: 14, y: 6)
                Press(tr(R.home_new_project), scale: 0.9, action: new) {
                    Icon(HomeIcons.shared.Plus, 24, Am.OnAccent)
                        .box(56)
                        .background(accentTint, in: Circle())
                        .overlay { Circle().strokeBorder(Color.white.opacity(0.22), lineWidth: 1) }
                        .shadow(color: accentTint.opacity(0.45), radius: 10, y: 3)
                }
            }
            .frame(maxWidth: wide ? 600 : 460).padding(.horizontal, 14).padding(.bottom, 6)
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
        .frame(height: 62).onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
        .contentShape(Rectangle()).simultaneousGesture(slide)
    }

    private func item(_ i: Int, _ name: Int32, _ on: ImageVector, _ off: ImageVector) -> some View {
        let active = page == i
        return Press(scale: 0.92, action: { if !active { Haptic.tick() }; go(i) }) {
            VStack(spacing: 3) {
                Icon(active ? on : off, 22, active ? accentTint : Am.HomeDim)
                label(tr(name), classic ? 11.5 : 10, active ? Am.Navy : Am.HomeDim, active ? .semibold : .medium).lineLimit(1).minimumScaleFactor(0.72)
            }
            .padding(.horizontal, 2).fill()
            .background {
                Capsule()
                    .fill(active ? accentTint.opacity(held ? 0.22 : classic ? 0.08 : 0.14) : .clear)
                    .padding(4)
            }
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
