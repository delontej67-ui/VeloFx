import AmApp
import SwiftUI

struct SettingsDrawer: View {
    let settings: AppSettings
    let close: () -> Void
    let advanced: () -> Void
    @State private var open: String?
    @State private var links = ReportLinks.companion.stored(context: Desk.shared.context)

    var body: some View {
        Hosted(make: { SettingsHost(settings: settings) }, stop: { $0.stop() }) { host in column(host) }
            .background { UnevenRoundedRectangle(bottomTrailingRadius: 44, topTrailingRadius: 44, style: .continuous).fill(Am.Card).ignoresSafeArea() }
            .modifier(FreshLinks(links: $links))
            .layer(open == "language") { LanguageDialog { open = nil } }
            .layer(open == "help") { HelpScreen(page: "index.html") { open = nil } }
            .layer(open == "shortcuts") { HelpScreen(page: "keyboard-shortcuts.html") { open = nil } }
            .layer(open == "about") { AboutScreen(settings: settings) { open = nil } }
            .layer(open == "crash") { CrashLogsScreen { open = nil } }
            .layer(open == "whatsNew") { CurrentNotes(settings: settings) { open = nil } }
    }

    private func column(_ host: SettingsHost) -> some View {
        let ids = settings.quickSettings
        return VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 0) {
                    label(tr(R.settings), 30, Am.HomeInk, .bold).wide(.leading).padding(.leading, 11).frame(minHeight: 50).accessibilityAddTraits(.isHeader)
                    ForEach(Array(ids.enumerated()), id: \.element) { i, id in
                        if SettingsDrawerKt.quickGap(last: i > 0 ? ids[i - 1] : nil, id: id) { Color.clear.frame(height: 10) }
                        DrawerQuickItem(id: id, settings: settings, host: host, links: links, advanced: advanced) { open = $0 }
                    }
                }
            }
            Press(tr(R.camera_open_settings), scale: 0.95, action: advanced) {
                Icon(ChromeIcons.shared.Gear, 26, Am.HomeInk).box(56).background(Am.HomePanel, in: Circle())
            }
            .padding(.vertical, 8)
        }
    }
}

struct DrawerQuickItem: View {
    let id: String
    let settings: AppSettings
    let host: SettingsHost
    let links: ReportLinks
    let advanced: () -> Void
    let open: (String) -> Void
    @Environment(\.openURL) private var openURL

    var body: some View {
        switch id {
        case "app": DrawerAppCard(settings: settings) { open("whatsNew") }
        case "advanced": VeloRow(icon: "slider.horizontal.3", text: tr(R.settings_advanced_open)) { advanced() }
        case "language": VeloRow(icon: "globe", text: tr(R.settings_language), value: I18nKt.currentLanguage(context: Desk.shared.context).nativeName) { open(id) }
        case "help":
            VStack(spacing: 10) {
                VeloRow(icon: "questionmark.circle.fill", text: tr(R.settings_help)) { open(id) }
                if DeskLayout.shared.keyboard { LinkRow(tr(R.desk_shortcuts)) { open("shortcuts") } }
            }
        case "tutorial": TutorialRows(settings: settings, drawer: true)
        case "about": VeloRow(icon: "info.circle.fill", text: tr(R.settings_about)) { open(id) }
        case "report": report
        case "discord":
            Press(tr(R.join_discord), scale: 0.98, action: { openLink(links.discord, openURL) }) {
                label(tr(R.join_discord), 13, Am.HomeInk).underline().padding(.horizontal, 15).padding(.vertical, 10).wide(.leading)
            }
            .padding(.horizontal, 6)
        case "crash": VeloRow(icon: "exclamationmark.triangle.fill", text: tr(R.crash_logs)) { open(id) }
        case "theme": card { ThemeRow(settings: settings, host: host) }
        case "accent": card { AccentRow(settings: settings) }
        case "font": card { FontRow(settings: settings, host: host) }
        case "duration": card { DurationRow(settings: settings) }
        case "vibration": card { PrefSwitch(tr(R.settings_vibration), settings.vibration) { settings.vibration = $0 } }
        case "transition": card { PrefSwitch(tr(R.settings_transition_in_preview), settings.transitionInPreview) { settings.transitionInPreview = $0 } }
        default: EmptyView()
        }
    }

    private var report: some View {
        HStack(spacing: 8) {
            Pill(text: tr(R.settings_report_issue), fill: Am.HomePanel, ink: Am.HomeInk, padding: 8, tall: true) { openLink(links.form, openURL) }
            Pill(text: tr(R.settings_suggest_feature), fill: Am.HomePanel, ink: Am.HomeInk, padding: 8, tall: true) { openLink(links.feature, openURL) }
        }
        .fixedSize(horizontal: false, vertical: true).padding(.horizontal, 6)
    }

    private func card<Inside: View>(@ViewBuilder _ inside: () -> Inside) -> some View {
        let mode = VeloFxLayout.current
        return inside().wide().background(Am.HomePanel, in: RoundedRectangle(cornerRadius: min(mode.cardRadius, 12), style: .continuous)).padding(.horizontal, 6)
    }
}

struct DrawerAppCard: View {
    let settings: AppSettings
    let whatsNew: () -> Void
    @Environment(\.layoutDirection) private var direction
    private let notes = WhatsNewNotes.shared.currentName(context: Desk.shared.context) != nil

    var body: some View {
        let version = IosPlatformKt.appVersion().trimmingCharacters(in: .whitespacesAndNewlines)
        let on = settings.autoUpdateCheck
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 0) {
                Text(verbatim: "V").font(.system(size: 26, weight: .black, design: .rounded)).foregroundStyle(Color(red: 0.545, green: 0.239, blue: 1.0))
                    .frame(width: 48, height: 48).background(Color.black, in: Circle()).padding(.trailing, 10)
                VStack(alignment: .leading, spacing: 0) {
                    label("VeloFx", 17, Am.HomeInk, .bold).lineLimit(1)
                    if !version.isEmpty { label(tr(R.about_version, isolated(version, direction)), 12, Am.HomeMid).lineLimit(1) }
                }
                .frame(maxWidth: 100, alignment: .leading).padding(.trailing, 8)
                Spacer(minLength: 0)
                Pill(text: tr(R.update_check_now), fill: Am.Navy, ink: Am.OnNavy, padding: 12, busy: Updates.shared.checking) {
                    Updates.shared.check(context: Desk.shared.context, settings: settings, manual: true)
                }
            }
            HStack(spacing: 8) {
                if notes { Pill(text: tr(R.settings_whats_new), fill: Am.Card, ink: Am.HomeInk, action: whatsNew) }
                Pill(text: tr(on ? R.settings_auto_check_on : R.settings_auto_check_off), fill: Am.Card, ink: Am.HomeInk) { settings.chooseUpdates(on: !on) }
                    .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .padding(EdgeInsets(top: 10, leading: 12, bottom: 12, trailing: 10)).wide(.leading)
        .background(Am.HomePanel, in: RoundedRectangle(cornerRadius: 16, style: .continuous)).padding(.horizontal, 6)
    }
}

func isolated(_ text: String, _ direction: SwiftUI.LayoutDirection) -> String { direction == .rightToLeft ? "\u{2066}\(text)\u{2069}" : text }

struct CurrentNotes: View {
    let settings: AppSettings
    let close: () -> Void

    var body: some View {
        if let notes = WhatsNewNotes.shared.current(context: Desk.shared.context) {
            WhatsNewDialog(notes: notes) { close(); WhatsNewNotes.shared.seen(context: Desk.shared.context, settings: settings) }
        }
    }
}
struct VeloRow: View {
    let icon: String
    let text: String
    var value: String? = nil
    let action: () -> Void

    var body: some View {
        Press(text, scale: 0.98, action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon).font(.system(size: 18)).foregroundStyle(Am.HomeAccent).frame(width: 26)
                label(text, 15, Am.HomeInk, .medium).lineLimit(2)
                Spacer(minLength: 4)
                if let value { label(value, 13, Am.HomeMid).lineLimit(1) }
                Image(systemName: "chevron.forward").font(.system(size: 13, weight: .semibold)).foregroundStyle(Am.HomeDim)
            }
            .padding(.horizontal, 14).frame(minHeight: 50)
            .background(Am.HomePanel, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .padding(.horizontal, 6)
    }
}
