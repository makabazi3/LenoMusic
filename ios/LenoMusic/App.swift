import SwiftUI
import UIKit
import UniformTypeIdentifiers

extension Color {
    static let jade = Color(red: 0.98, green: 0.18, blue: 0.28)
    static let mintWash = Color.jade.opacity(0.10)
}


struct LiquidGlass: ViewModifier {
    var radius: CGFloat = 24
    func body(content: Content) -> some View {
        content
            .background { RoundedRectangle(cornerRadius: radius, style: .continuous).fill(.ultraThinMaterial).overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).fill(.white.opacity(0.38))) }
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(LinearGradient(colors: [.white.opacity(0.85), .white.opacity(0.15), Color.jade.opacity(0.25), .white.opacity(0.55)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
            }
            .overlay(alignment: .top) {
                Capsule().fill(LinearGradient(colors: [.white.opacity(0.55), .clear], startPoint: .top, endPoint: .bottom))
                    .frame(height: 14).padding(.horizontal, 18).blur(radius: 3).allowsHitTesting(false)
            }
            .shadow(color: .black.opacity(0.12), radius: 16, y: 8)
    }
}
extension View { func liquidGlass(radius: CGFloat = 24) -> some View { modifier(LiquidGlass(radius: radius)) } }

struct GlassBackdrop: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red:0.90,green:0.98,blue:0.94), Color(red:0.82,green:0.93,blue:0.98), Color(red:0.96,green:0.92,blue:0.98)], startPoint: .topLeading, endPoint: .bottomTrailing)
            Circle().fill(Color.jade.opacity(0.28)).frame(width: 280).blur(radius: 60).offset(x: -130, y: -260)
            Circle().fill(Color.cyan.opacity(0.30)).frame(width: 240).blur(radius: 55).offset(x: 150, y: -80)
            Circle().fill(Color.purple.opacity(0.20)).frame(width: 260).blur(radius: 65).offset(x: 110, y: 300)
        }.ignoresSafeArea()
    }
}

@main struct LenoMusicApp: App {
    @StateObject private var player = Player()
    var body: some Scene {
        WindowGroup {
            Root().environmentObject(player).tint(.jade)
        }
    }
}

struct Root: View {
    @EnvironmentObject var player: Player
    @State private var expanded = false
    @State private var file: URL?
    @State private var tab = 0
    let tabs = [("主页","house.fill"),("广播","dot.radiowaves.left.and.right"),("资料库","music.note.square.stack.fill"),("搜索","magnifyingglass")]
    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch tab {
                case 0: NavigationStack { HomeView() }
                case 1: NavigationStack { RadioView() }
                case 2: NavigationStack { LibraryMenuView() }
                default: NavigationStack { SearchView() }
                }
            }.frame(maxWidth: .infinity, maxHeight: .infinity)
            VStack(spacing: 8) {
                if let track = player.current {
                    HStack(spacing: 12) {
                        Button { expanded = true } label: {
                            HStack(spacing: 10) {
                                Cover(track: track, size: 40)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(track.title).font(.subheadline.weight(.semibold)).foregroundStyle(.primary)
                                    Text(player.loading ? player.tag : track.artist).font(.caption).foregroundStyle(.secondary)
                                }.lineLimit(1)
                                Spacer()
                            }.contentShape(Rectangle())
                        }.buttonStyle(.plain)
                        Button(action: player.toggle) {
                            Image(systemName: player.playing || player.loading ? "pause.fill" : "play.fill").font(.title3).foregroundStyle(.primary).frame(width: 36, height: 40)
                        }
                        Button { player.skip(1) } label: { Image(systemName: "forward.fill").foregroundStyle(.secondary).frame(width: 36, height: 40) }
                    }.padding(.horizontal, 12).padding(.vertical, 6).liquidGlass(radius: 18)
                }
                HStack(spacing: 0) {
                    ForEach(Array(tabs.enumerated()), id: \.offset) { idx, t in
                        Button { withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { tab = idx }; UIImpactFeedbackGenerator(style: .light).impactOccurred() } label: {
                            VStack(spacing: 3) {
                                Image(systemName: t.1).font(.system(size: 20)).scaleEffect(tab == idx ? 1.12 : 1)
                                Text(t.0).font(.caption2)
                            }.frame(maxWidth: .infinity).padding(.vertical, 8)
                            .foregroundStyle(tab == idx ? Color.blue : Color.primary)
                            .background(tab == idx ? Color.primary.opacity(0.07) : Color.clear, in: Capsule())
                        }.buttonStyle(.plain)
                    }
                }.padding(6).liquidGlass(radius: 32)
            }.padding(.horizontal, 16).padding(.bottom, 8)
        }
        .overlay(alignment: .top) { Notice() }
        .sheet(isPresented: $expanded) { NowPlaying().presentationDetents([.large]).presentationDragIndicator(.visible).presentationCornerRadius(28) }
        .onOpenURL { if $0.isFileURL { file = $0 } }
        .sheet(isPresented: Binding(get: { file != nil }, set: { if !$0 { file = nil } })) { ImportView(initial: file) }
    }
}

struct HomeView: View {
    @EnvironmentObject var player: Player
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Text("主页").font(.largeTitle.bold())
                NavigationLink { Tracks(page: .mix) } label: {
                    ZStack(alignment: .bottomLeading) {
                        LinearGradient(colors: [Color(red:0.45,green:0.02,blue:0.08), Color(red:0.85,green:0.10,blue:0.20)], startPoint: .topLeading, endPoint: .bottomTrailing)
                        VStack(alignment: .leading, spacing: 6) {
                            Image(systemName: "waveform").font(.system(size: 44, weight: .bold)).foregroundStyle(.white)
                            Text("每日推荐").font(.title.bold()).foregroundStyle(.white)
                            Text("新歌榜 · 热歌榜，免费畅听").font(.subheadline).foregroundStyle(.white.opacity(0.85))
                        }.padding(22)
                    }.frame(height: 300).clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }.buttonStyle(.plain)
                if !player.library.history.isEmpty {
                    Text("最近播放").font(.title3.bold())
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 14) {
                            ForEach(player.library.history.prefix(10)) { song in
                                Button { player.play(player.library.history, at: song) } label: {
                                    VStack(alignment: .leading, spacing: 6) {
                                        Cover(track: song, size: 120)
                                        Text(song.title).font(.subheadline.weight(.medium)).foregroundStyle(.primary).lineLimit(1).frame(width: 120, alignment: .leading)
                                        Text(song.artist).font(.caption).foregroundStyle(.secondary).lineLimit(1).frame(width: 120, alignment: .leading)
                                    }
                                }.buttonStyle(.plain)
                            }
                        }
                    }
                }
                Text("我的歌单").font(.title3.bold())
                if player.library.playlists.isEmpty {
                    Text("去资料库新建歌单，或搜索歌曲开始听").font(.subheadline).foregroundStyle(.secondary)
                }
                ForEach(player.library.playlists) { list in
                    NavigationLink { Tracks(page: .list(list.id)) } label: {
                        HStack(spacing: 14) {
                            Cover(track: list.tracks.first, size: 56)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(list.title).font(.headline).foregroundStyle(.primary).lineLimit(1)
                                Text("\(list.tracks.count) 首歌曲").font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").font(.caption).foregroundStyle(.secondary)
                        }
                    }.buttonStyle(.plain)
                    Divider()
                }
            }.padding(.horizontal, 20).padding(.top, 8).padding(.bottom, 150)
        }.navigationBarHidden(true)
    }
}


struct RadioView: View {
    @EnvironmentObject var player: Player
    @State private var loading = ""
    let stations: [(String,String,String,[Color])] = [
        ("流行电台","热门流行 · 连续播放","流行热歌",[.red,.orange]),
        ("华语电台","华语经典与新声","华语经典",[.purple,.pink]),
        ("欧美电台","欧美热门单曲","欧美流行",[.blue,.cyan]),
        ("经典老歌","岁月金曲 · 百听不厌","经典老歌",[.brown,.orange]),
        ("新歌电台","最新发行抢先听","新歌",[.green,.mint]),
        ("伤感情歌","深夜emo专属","伤感情歌",[.indigo,.purple]),
    ]
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("广播").font(.largeTitle.bold())
                NavigationLink { Tracks(page: .mix) } label: {
                    ZStack(alignment: .bottomLeading) {
                        LinearGradient(colors: [.black, Color(red:0.55,green:0.05,blue:0.12)], startPoint: .topLeading, endPoint: .bottomTrailing)
                        VStack(alignment: .leading, spacing: 6) {
                            Label("直播", systemImage: "dot.radiowaves.left.and.right").font(.caption.bold()).foregroundStyle(.white)
                                .padding(.horizontal,10).padding(.vertical,5).background(Color.jade, in: Capsule())
                            Text("每日推荐电台").font(.title.bold()).foregroundStyle(.white)
                            Text("新歌榜 · 热歌榜").font(.subheadline).foregroundStyle(.white.opacity(0.8))
                        }.padding(22)
                    }.frame(height: 220).clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }.buttonStyle(.plain)
                Text("电台").font(.title3.bold())
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                    ForEach(stations, id: \.0) { st in
                        Button { playStation(st) } label: {
                            ZStack(alignment: .bottomLeading) {
                                LinearGradient(colors: st.3, startPoint: .topLeading, endPoint: .bottomTrailing)
                                VStack(alignment: .leading, spacing: 4) {
                                    if loading == st.0 { ProgressView().tint(.white) }
                                    else { Image(systemName: "play.circle.fill").font(.title).foregroundStyle(.white) }
                                    Text(st.0).font(.headline).foregroundStyle(.white)
                                    Text(st.1).font(.caption).foregroundStyle(.white.opacity(0.85)).lineLimit(1)
                                }.padding(14)
                            }.frame(height: 150).clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }.buttonStyle(.plain).disabled(!loading.isEmpty)
                    }
                }
            }.padding(.horizontal, 20).padding(.top, 8).padding(.bottom, 150)
        }.navigationBarHidden(true)
    }
    func playStation(_ st: (String,String,String,[Color])) {
        loading = st.0
        Task {
            let songs = (try? await Catalog.search(.net, st.2)) ?? []
            loading = ""
            if !songs.isEmpty { player.play(songs.shuffled()) }
        }
    }
}

struct LibraryMenuView: View {
    @EnvironmentObject var player: Player
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text("资料库").font(.largeTitle.bold()).padding(.bottom, 18)
                row("music.note.list", "播放列表") { LibraryView() }
                row("arrow.down.to.line", "下载") { Tracks(page: .downloads) }
                row("clock.arrow.circlepath", "最近播放") { Tracks(page: .history) }
                row("sparkles", "每日推荐") { Tracks(page: .mix) }
            }.padding(.horizontal, 20).padding(.top, 8).padding(.bottom, 150)
        }.navigationBarHidden(true)
    }
    func row<D: View>(_ icon: String, _ title: String, @ViewBuilder dest: () -> D) -> some View {
        VStack(spacing: 0) {
            NavigationLink { dest() } label: {
                HStack(spacing: 16) {
                    Image(systemName: icon).font(.title3).foregroundStyle(Color.jade).frame(width: 28)
                    Text(title).font(.body).foregroundStyle(.primary)
                    Spacer()
                    Image(systemName: "chevron.right").font(.caption).foregroundStyle(.secondary)
                }.padding(.vertical, 14)
            }.buttonStyle(.plain)
            Divider().padding(.leading, 44)
        }
    }
}

struct Notice: View {
    @EnvironmentObject var player: Player
    var body: some View {
        if !player.notice.isEmpty {
            Text(player.notice).font(.subheadline.bold()).padding(.horizontal,16).padding(.vertical,10).liquidGlass(radius: 22).padding(8).allowsHitTesting(false)
        }
    }
}

struct Cover: View {
    let track: Track?
    let size: CGFloat
    var body: some View {
        ZStack {
            Color.mintWash
            Image(systemName: "waveform").font(.system(size: size * 0.40)).foregroundStyle(Color.jade)
            if let cover = track?.cover, !cover.isEmpty {
                AsyncImage(url: URL(string: cover)) { phase in
                    if let image = phase.image { image.resizable().aspectRatio(contentMode: .fill) }
                }
            }
        }.frame(width: size, height: size).clipShape(RoundedRectangle(cornerRadius: min(22, size * 0.19), style: .continuous))
    }
}

struct TrackTitle: View {
    let track: Track
    let subtitle: String
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(track.title).font(.body.weight(.medium))
            Text(subtitle).font(.caption).foregroundStyle(.secondary)
        }.lineLimit(1)
    }
}

struct LibraryView: View {
    @EnvironmentObject var player: Player
    @State private var importing = false
    @State private var creating = false
    @State private var selecting = false
    @State private var deleting = false
    @State private var selected = Set<UUID>()
    @State private var name = ""
    private var lists: [Playlist] { player.library.playlists }

    var body: some View {
        ZStack { GlassBackdrop()
        ScrollView {
            LazyVStack(spacing: 17) {
                NavigationLink { SearchView() } label: {
                    Label("搜索歌曲、歌手", systemImage: "magnifyingglass")
                        .frame(maxWidth: .infinity, alignment: .leading).padding(13)
                        .foregroundStyle(.secondary).liquidGlass(radius: 20)
                }
                NavigationLink { Tracks(page: .mix) } label: { MixBanner() }.buttonStyle(.plain)
                HStack {
                    if selecting {
                        Button(selected.count == lists.count ? "取消全选" : "全选") {
                            selected = selected.count == lists.count ? [] : Set(lists.map(\.id))
                        }
                        Button("删除 \(selected.count)", role: .destructive) { deleting = true }.disabled(selected.isEmpty)
                    } else {
                        Button { name = ""; creating = true } label: { Label("新建", systemImage: "plus") }
                            .buttonStyle(.borderedProminent).buttonBorderShape(.capsule)
                        Button { importing = true } label: { Label("导入", systemImage: "square.and.arrow.down") }
                            .buttonStyle(.bordered).buttonBorderShape(.capsule)
                    }
                    Spacer()
                    if !lists.isEmpty {
                        Button(selecting ? "完成" : "管理") { selecting.toggle(); selected.removeAll() }
                    }
                }.font(.subheadline.weight(.medium))
                ForEach(lists) { list in
                    if selecting {
                        Button {
                            if !selected.insert(list.id).inserted { selected.remove(list.id) }
                        } label: {
                            HStack {
                                Image(systemName: selected.contains(list.id) ? "checkmark.circle.fill" : "circle")
                                playlistRow(list)
                            }
                        }.buttonStyle(.plain)
                    } else {
                        NavigationLink { Tracks(page: .list(list.id)) } label: {
                            playlistRow(list)
                        }.buttonStyle(.plain).contextMenu {
                            Button("多选") { selected = [list.id]; selecting = true }
                        }
                    }
                }
                if lists.isEmpty { Text("新建歌单，或导入你收藏的音乐").font(.subheadline).foregroundStyle(.secondary).padding(.top, 44) }
            }.padding(.horizontal, 20).padding(.vertical, 12)
        }
        }
        .navigationTitle("我的歌单")
        .toolbar {
            NavigationLink { Tracks(page: .history) } label: { Image(systemName: "clock.arrow.circlepath").accessibilityLabel("最近播放") }
        }
        .alert("新建歌单", isPresented: $creating) {
            TextField("歌单名称", text: $name)
            Button("取消", role: .cancel) {}
            Button("新建") { player.create(Playlist(title: name)) }.disabled(name.trim.isEmpty)
        }
        .confirmationDialog("删除所选的 \(selected.count) 个歌单？", isPresented: $deleting, titleVisibility: .visible) {
            Button("删除歌单", role: .destructive) { player.removeLists(selected); selecting = false; selected.removeAll() }
        }
        .sheet(isPresented: $importing) { ImportView(initial: nil) }
    }

    func playlistRow(_ list: Playlist) -> some View {
        HStack(spacing: 14) {
            Cover(track: list.tracks.first, size: 58)
            VStack(alignment: .leading, spacing: 6) {
                Text(list.title).font(.headline).lineLimit(1)
                Text("\(list.tracks.count) 首歌曲").font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            if !selecting { Image(systemName: "chevron.right").font(.caption).foregroundStyle(.secondary) }
        }.padding(12).liquidGlass(radius: 22).contentShape(Rectangle())
    }
}

struct MixBanner: View {
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 7) {
                Text("每日推荐").font(.title2.bold())
                Text("新歌榜  ·  热歌榜").font(.caption).opacity(0.75)
                Label("听一听", systemImage: "play.fill").font(.caption.bold()).foregroundStyle(.white)
                    .padding(.horizontal, 15).padding(.vertical, 8).background(Color.jade, in: Capsule())
            }.foregroundStyle(Color(red: 0.05, green: 0.22, blue: 0.16))
            Spacer()
            ZStack {
                Circle().fill(AngularGradient(colors: [.black, Color(white: 0.30), .black, Color(white: 0.23), .black], center: .center))
                ForEach(0..<10, id: \.self) { i in Circle().stroke(.white.opacity(0.12), lineWidth: 0.6).padding(CGFloat(5 + i * 3)) }
                Circle().fill(Color(red: 1, green: 0.82, blue: 0.48)).frame(width: 43)
                Circle().fill(Color.jade).frame(width: 10)
                Capsule().fill(.white).frame(width: 5, height: 65).rotationEffect(.degrees(24)).offset(x: 48, y: -22)
            }.frame(width: 116, height: 116).offset(y: 9)
        }.padding(.horizontal, 20).padding(.vertical, 8)
            .background(LinearGradient(colors: [Color(red: 0.87, green: 0.96, blue: 0.86), Color(red: 0.67, green: 0.88, blue: 0.80)], startPoint: .topLeading, endPoint: .bottomTrailing))
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

struct ImportView: View {
    let initial: URL?
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var player: Player
    @State private var text = ""
    @State private var name = ""
    @State private var error = ""
    @State private var preview: Playlist?
    @State private var choose = false
    @State private var reading = false
    var body: some View {
        NavigationStack {
            Form {
                if let preview {
                    Section("歌单名称") { TextField("名称", text: $name) }
                    Section("共 \(preview.tracks.count) 首 · 保留原顺序") {
                        ForEach(preview.tracks.prefix(5)) { song in TrackTitle(track: song, subtitle: song.artist) }
                    }
                    Button("确认导入") { player.create(Playlist(title: name, tracks: preview.tracks)); dismiss() }
                    Button("重新选择") { self.preview = nil }
                } else {
                    Section("粘贴公开歌单链接，或每行填写「歌手 - 歌名」") {
                        TextEditor(text: $text).frame(minHeight: 118)
                        Button("读取歌单") { read(nil) }.disabled(text.trim.isEmpty || reading)
                    }
                    Button("选择 TXT、CSV、M3U 或 JSON 文件") { choose = true }.disabled(reading)
                    if reading { ProgressView("正在读取…") }
                }
                if !error.isEmpty { Text(error).foregroundStyle(.red) }
            }
            .navigationTitle("导入歌单").navigationBarTitleDisplayMode(.inline)
            .toolbar { Button("取消") { dismiss() } }
            .fileImporter(isPresented: $choose, allowedContentTypes: [.data]) { result in
                if case .success(let url) = result { read(url) }
            }
            .onAppear { if let initial, !reading && preview == nil { read(initial) } }
        }
    }
    func read(_ url: URL?) {
        reading = true
        error = ""
        let input = text
        Task {
            defer { reading = false }
            do {
                let list = try await Self.load(url, input)
                preview = list
                name = list.title
            } catch { self.error = "读取失败，请检查公开链接或改用 8 MB 以内的文本歌单。" }
        }
    }
    nonisolated static func load(_ url: URL?, _ text: String) async throws -> Playlist {
        guard let url else { return try await Catalog.playlist(text) }
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }
        let handle = try FileHandle(forReadingFrom: url)
        defer { try? handle.close() }
        let limit = 8 * 1024 * 1024
        guard let bytes = try handle.read(upToCount: limit + 1), bytes.count <= limit,
              let string = String(data: bytes, encoding: .utf8) ?? String(data: bytes, encoding: .utf16),
              !string.contains("\0") else { throw URLError(.cannotDecodeContentData) }
        return try await Catalog.playlist(string, filename: url.deletingPathExtension().lastPathComponent)
    }
}
