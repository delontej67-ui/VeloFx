import AVFoundation
import ImageIO
import PhotosUI
import UniformTypeIdentifiers
import AmApp
import SwiftUI

private let cardShape = RoundedRectangle(cornerRadius: 12, style: .continuous)

struct ToolsCustomizeButton: View {
    let action: () -> Void

    var body: some View {
        let name = tr(R.tools_customize)
        Press(name, action: action) { Icon(DrawingIcons.shared.Tune, 24, Am.Navy).box(44) }
    }
}

struct ToolsTab: View {
    let app: IosAppState
    @Binding var customizing: Bool
    let open: (String) -> Void
    @State private var shown = 0
    @State private var compressFrom: Uri?
    @State private var adding = false
    @State private var asking = false
    @State private var userOpen: InstalledTool?
    @State private var gridWidth: CGFloat = 0
    @Environment(\.tablet) private var tablet
    @Environment(\.wide) private var wide

    var body: some View {
        let settings = app.settings
        let hidden = settings.toolsHidden
        let order = settings.toolOrder.filter { !hidden.contains($0) }
        let more = settings.toolOrder.filter { hidden.contains($0) }
        ScrollView {
            VStack(spacing: 0) {
                Color.clear.frame(height: 24)
                label("Tools", 30, Am.HomeInk, .bold).frame(maxWidth: .infinity, alignment: .leading).padding(.bottom, 16)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: wide || tablet ? 5 : 3), spacing: 10) {
                    ForEach(order, id: \.self) { card($0) }
                }
                if !more.isEmpty {
                    Color.clear.frame(height: order.isEmpty ? 0 : 12)
                    AddMoreTools { adding = true }
                }
                Color.clear.frame(height: 16)
                AddedToolsSection { userOpen = $0 }
                Color.clear.frame(height: 28)
                ToolsFooter()
                Color.clear.frame(height: 28)
            }
            .padding(.horizontal, 16)
        }
        .fill(.top)
        .layer(shown != 0) { screen }
        .layer(customizing) { CustomizeToolsSheet(settings: settings) { customizing = false } }
        .layer(asking) {
            AppDialog(tr(R.tools_downloader), tr(R.tools_downloader_intro_plain, DownloaderAddOn.shared.megabytes), cancel: { asking = false }) {
                DialogPill(tr(R.home_back), primary: false) { asking = false }
                DialogPill(tr(R.downloader_download)) { asking = false; DownloaderAddOn.shared.get(tell: true) }
            }
        }
        .layer(adding) { AddToolsSheet(settings: settings) { adding = false } }
        .layer(userOpen) { tool in ToolPage(tool: tool) { userOpen = nil } }
    }

    @ViewBuilder private var screen: some View {
        switch shown {
        case 1: CompressScreen(from: compressFrom) { shown = 0; compressFrom = nil }
        case 2: DownloaderScreen(app: app, open: { shown = 0; open($0) }, compress: { compressFrom = $0; shown = 1 }) { shown = 0 }
        case 3: TrimScreen { shown = 0 }
        case 4: ExtractAudioScreen { shown = 0 }
        case 5: GifScreen { shown = 0 }
        case 6: EnhanceImageScreen { shown = 0 }
        case 8: ConvertImageScreen { shown = 0 }
        case 9: MergeScreen { shown = 0 }
        case 10: SplitLayersScreen(state: nil) { shown = 0 }
        case 11: SmoothSlowmoScreen(engine: nil) { shown = 0 }
        case 7: SendScreen(app: app) { shown = 0 }
        default: EmptyView()
        }
    }

    private func card(_ id: String) -> some View {
        let info = ToolsTabKt.toolInfo(id: id)
        let waiting = id == "downloader" && !DownloaderAddOn.shared.ready
        return Press(tr(info.title), scale: 0.95, action: {
            switch id {
            case "downloader" where !DownloaderAddOn.shared.ready: if DownloaderAddOn.shared.getting < 0 { asking = true }
            case "importer": if !app.opening { app.projectLinkInput = "" }
            default: compressFrom = nil; shown = Int(info.open)
            }
        }) {
            VStack(spacing: 6) {
                Icon(info.icon, 22, Am.HomeAccent)
                label(tr(info.title), 13, Am.HomeInk, .semibold).multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.75)
                if waiting { label(DownloaderAddOn.shared.getting < 0 ? "Download" : "Downloading…", 11, Am.HomeAccent, .medium) }
            }
            .padding(8)
            .frame(maxWidth: .infinity).frame(height: 84)
            .background(Am.Card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private func grid(_ order: [String]) -> some View {
        let columns = min(max(Int((gridWidth + 16) / 336), 1), 3)
        let rows = stride(from: 0, to: order.count, by: columns).map { Array(order[$0..<min($0 + columns, order.count)]) }
        return VStack(spacing: 16) {
            ForEach(rows, id: \.self) { row in
                HStack(spacing: 16) {
                    ForEach(row, id: \.self) { card($0).frame(maxHeight: .infinity) }
                    ForEach(0..<(columns - row.count), id: \.self) { _ in Color.clear.frame(maxWidth: .infinity) }
                }
                .fixedSize(horizontal: false, vertical: true)
            }
        }
        .background { GeometryReader { space in Color.clear.onAppear { gridWidth = space.size.width }.onChange(of: space.size.width) { _, now in gridWidth = now } } }
    }
}

private struct AddMoreTools: View {
    let action: () -> Void

    var body: some View {
        let mode = VeloFxLayout.current
        let shape = RoundedRectangle(cornerRadius: mode.cardRadius, style: .continuous)
        Press(scale: 0.98, action: action) {
            HStack(spacing: 10) {
                Icon(HomeIcons.shared.Plus, 22, Am.HomeAccent)
                label(tr(R.tools_add_more), 17, Am.HomeAccent, .bold)
            }
            .padding(.horizontal, 16).padding(.vertical, 12).wide().frame(minHeight: 64)
            .background(Am.HomeAccent.opacity(0.1), in: shape)
            .overlay { shape.strokeBorder(Am.HomeAccent.opacity(0.55), lineWidth: 1.5) }
        }
    }
}

private struct AddToolsSheet: View {
    let settings: AppSettings
    let close: () -> Void

    var body: some View {
        let hidden = settings.toolsHidden
        let off = settings.toolOrder.filter { hidden.contains($0) }
        ToolSheet(tr(R.tools_add_more), closeButton: true, back: close) {
            Color.clear.frame(height: 16)
            VStack(spacing: 10) { ForEach(off, id: \.self) { row($0) } }
            Color.clear.frame(height: 24)
        }
        .onChange(of: off.isEmpty, initial: true) { _, none in if none { close() } }
    }

    private func row(_ id: String) -> some View {
        let tool = ToolsTabKt.toolInfo(id: id)
        let mode = VeloFxLayout.current
        let shape = RoundedRectangle(cornerRadius: mode.cardRadius, style: .continuous)
        let badge = RoundedRectangle(cornerRadius: mode.badgeRadius == 999 ? 22 : mode.badgeRadius, style: .continuous)
        return HStack(spacing: 0) {
            Icon(tool.icon, 22, Am.OnAccent).box(44).background(Am.Accent, in: badge)
            VStack(alignment: .leading, spacing: 0) {
                label(tr(tool.title), 17, Am.Navy, .bold)
                label(tr(tool.about), 14, Am.HomeDim).lineSpacing(0.3)
            }
            .wide(.leading).padding(.leading, 14)
            BigButton(tr(R.community_add)) { var next = settings.toolsHidden; next.remove(id); settings.toolsHidden = next }
                .fixedSize(horizontal: true, vertical: false).frame(minWidth: 72).padding(.leading, 10)
        }
        .padding(14).background(Am.Card, in: shape)
        .overlay { if mode.cardBorderWidth > 0 { shape.strokeBorder(Am.HomeLine.opacity(mode.sharpChrome ? 0.9 : 0.6), lineWidth: mode.cardBorderWidth) } }
    }
}

private struct ToolCard: View {
    let icon: ImageVector
    let title: String
    let about: String
    var addOn = false
    let action: () -> Void

    private var missing: String {
        let getting = DownloaderAddOn.shared.getting
        return getting >= 0 ? tr(R.tools_download_progress, getting) : tr(R.tools_download_addon, DownloaderAddOn.shared.megabytes)
    }

    var body: some View {
        let mode = VeloFxLayout.current
        let shape = RoundedRectangle(cornerRadius: mode.cardRadius, style: .continuous)
        let badge = RoundedRectangle(cornerRadius: mode.badgeRadius == 999 ? 28 : mode.badgeRadius + 2, style: .continuous)
        Press(scale: 0.98, action: action) {
            HStack(spacing: 0) {
                Icon(icon, mode.sharpChrome ? 24 : 28, Am.OnAccent).box(mode.prefersCompactCards ? 48 : 56).background(Am.Accent, in: badge).opacity(addOn ? 0.45 : 1)
                VStack(alignment: .leading, spacing: 4) {
                    label(title, mode.prefersCompactCards ? 17 : 19, Am.Navy, .bold).opacity(addOn ? 0.45 : 1)
                    label(about, 15, Am.HomeDim).lineSpacing(2.1).opacity(addOn ? 0 : 1).accessibilityHidden(addOn)
                        .overlay(alignment: .topLeading) { if addOn { label(missing, 15, Am.Accent, .bold).lineLimit(1) } }
                }
                .wide(.leading).padding(.leading, 16)
                Icon(HomeIcons.shared.ChevronRight, 24, Am.HomeMid).opacity(addOn ? 0.45 : 1)
            }
            .padding(mode.prefersCompactCards ? 12 : 16).wide().frame(minHeight: mode.prefersCompactCards ? 86 : 104)
            .background(Am.Card, in: shape)
            .overlay { if mode.cardBorderWidth > 0 { shape.strokeBorder(Am.HomeLine.opacity(mode.sharpChrome ? 0.95 : 0.6), lineWidth: mode.cardBorderWidth) } }
        }
    }
}

private struct ToolsFooter: View {
    var body: some View {
        VStack(spacing: 14) {
            VeloExtras()
            label("Discord coming soon", 14, Am.HomeDim, .medium)
        }
    }
}

struct VeloMovie: Transferable {
    let url: URL
    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(contentType: .movie) { SentTransferredFile($0.url) } importing: { received in
            let copy = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + "." + received.file.pathExtension)
            try FileManager.default.copyItem(at: received.file, to: copy)
            return VeloMovie(url: copy)
        }
    }
}

struct VeloExtras: View {
    @State private var gif: PhotosPickerItem?
    @State private var mute: PhotosPickerItem?
    @State private var result: URL?
    @State private var status = ""
    @State private var busy = false

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                PhotosPicker(selection: $gif, matching: .videos) { tile("Video to GIF", "photo.stack") }
                PhotosPicker(selection: $mute, matching: .videos) { tile("Remove sound", "speaker.slash") }
            }
            .disabled(busy)
            if !status.isEmpty { label(status, 13, Am.HomeMid) }
            if let result {
                ShareLink(item: result) {
                    label("Save or share", 14, Am.OnAccent, .semibold).padding(.horizontal, 20).frame(height: 40).background(Am.Accent, in: Capsule())
                }
            }
        }
        .onChange(of: gif) { if let item = gif { gif = nil; run(item, VeloConvert.gif) } }
        .onChange(of: mute) { if let item = mute { mute = nil; run(item, VeloConvert.mute) } }
    }

    private func tile(_ name: String, _ icon: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon).font(.system(size: 20)).foregroundStyle(Am.HomeAccent)
            label(name, 13, Am.HomeInk, .semibold)
        }
        .frame(maxWidth: .infinity).frame(height: 76)
        .background(Am.Card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func run(_ item: PhotosPickerItem, _ convert: @escaping (URL) async throws -> URL) {
        busy = true
        result = nil
        status = "Working…"
        Task { @MainActor in
            do {
                guard let movie = try await item.loadTransferable(type: VeloMovie.self) else { throw CocoaError(.fileReadUnknown) }
                result = try await convert(movie.url)
                status = "Done"
                try? FileManager.default.removeItem(at: movie.url)
            } catch {
                status = "That video didn’t work. Try another one."
            }
            busy = false
        }
    }
}

enum VeloConvert {
    // first 10 seconds, 10 frames a second, at most 480 pixels on the long side
    static func gif(_ url: URL) async throws -> URL {
        let asset = AVURLAsset(url: url)
        let seconds = try await asset.load(.duration).seconds
        let frames = AVAssetImageGenerator(asset: asset)
        frames.appliesPreferredTrackTransform = true
        frames.maximumSize = CGSize(width: 480, height: 480)
        let out = FileManager.default.temporaryDirectory.appendingPathComponent("VeloFx.gif")
        let count = max(1, Int(min(seconds, 10) * 10))
        guard let gif = CGImageDestinationCreateWithURL(out as CFURL, UTType.gif.identifier as CFString, count, nil) else { throw CocoaError(.fileWriteUnknown) }
        CGImageDestinationSetProperties(gif, [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFLoopCount: 0]] as CFDictionary)
        for i in 0..<count {
            let frame = try await frames.image(at: CMTime(seconds: Double(i) / 10, preferredTimescale: 600)).image
            CGImageDestinationAddImage(gif, frame, [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFDelayTime: 0.1]] as CFDictionary)
        }
        guard CGImageDestinationFinalize(gif) else { throw CocoaError(.fileWriteUnknown) }
        return out
    }

    static func mute(_ url: URL) async throws -> URL {
        let asset = AVURLAsset(url: url)
        let silent = AVMutableComposition()
        guard let video = try await asset.loadTracks(withMediaType: .video).first,
              let track = silent.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid) else { throw CocoaError(.fileReadUnknown) }
        try track.insertTimeRange(try await video.load(.timeRange), of: video, at: .zero)
        track.preferredTransform = try await video.load(.preferredTransform)
        let out = FileManager.default.temporaryDirectory.appendingPathComponent("VeloFx-muted.mov")
        try? FileManager.default.removeItem(at: out)
        guard let export = AVAssetExportSession(asset: silent, presetName: AVAssetExportPresetPassthrough) else { throw CocoaError(.fileWriteUnknown) }
        export.outputURL = out
        export.outputFileType = .mov
        await export.export()
        guard export.status == .completed else { throw export.error ?? CocoaError(.fileWriteUnknown) }
        return out
    }
}
