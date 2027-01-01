import ActivityKit
import AppIntents
import SwiftUI
import WidgetKit

struct CoverThumb: View {
    let url: String?
    var size: CGFloat = 28
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size*0.22).fill(Color(red:0.98,green:0.18,blue:0.28).opacity(0.25))
            Image(systemName: "music.note").font(.system(size: size*0.45)).foregroundStyle(Color(red:0.98,green:0.18,blue:0.28))
            if let url, let u = URL(string: url) {
                AsyncImage(url: u) { phase in
                    if let image = phase.image { image.resizable().aspectRatio(contentMode: .fill) }
                }
            }
        }.frame(width: size, height: size).clipShape(RoundedRectangle(cornerRadius: size*0.22, style: .continuous))
    }
}

@main struct LenoWidgetBundle: WidgetBundle {
    var body: some Widget { MusicLiveActivity() }
}

struct MusicLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: MusicActivityAttributes.self) { context in
            HStack(spacing: 12) {
CoverThumb(url: context.state.cover, size: 44)
                VStack(alignment: .leading, spacing: 2) {
                    Text(context.state.title).font(.headline).lineLimit(1)
                    Text(context.state.artist).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                }
                Spacer()
                Button(intent: PreviousTrackIntent()) { Image(systemName: "backward.end.fill") }.buttonStyle(.plain)
                Button(intent: TogglePlayIntent()) { Image(systemName: context.state.playing ? "pause.fill" : "play.fill") }.buttonStyle(.plain)
                Button(intent: NextTrackIntent()) { Image(systemName: "forward.end.fill") }.buttonStyle(.plain)
                if let end = context.state.endDate {
                    Text(timerInterval: Date()...end, countsDown: true).font(.caption.monospacedDigit()).frame(width: 44)
                }
            }.padding()
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
CoverThumb(url: context.state.cover, size: 40).padding(.leading, 6)
                }
                DynamicIslandExpandedRegion(.center) {
                    VStack(spacing: 2) {
                        Text(context.state.title).font(.headline).lineLimit(1)
                        Text(context.state.artist).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Image(systemName: context.state.playing ? "pause.fill" : "play.fill").padding(.trailing, 6)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(spacing: 8) {
                        if let end = context.state.endDate {
                            ProgressView(timerInterval: Date()...end, countsDown: false).tint(Color(red: 0.98, green: 0.18, blue: 0.28))
                        }
                        HStack(spacing: 44) {
                            Button(intent: PreviousTrackIntent()) { Image(systemName: "backward.end.fill").font(.title3) }.buttonStyle(.plain)
                            Button(intent: TogglePlayIntent()) { Image(systemName: context.state.playing ? "pause.fill" : "play.fill").font(.title2) }.buttonStyle(.plain)
                            Button(intent: NextTrackIntent()) { Image(systemName: "forward.end.fill").font(.title3) }.buttonStyle(.plain)
                        }
                    }.padding(.horizontal, 8)
                }
            } compactLeading: {
                CoverThumb(url: context.state.cover, size: 24)
            } compactTrailing: {
                Image(systemName: context.state.playing ? "pause.fill" : "play.fill")
            } minimal: {
                CoverThumb(url: context.state.cover, size: 24)
            }
        }
    }
}
