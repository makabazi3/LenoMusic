import ActivityKit
import AppIntents
import SwiftUI
import WidgetKit

@main struct LenoWidgetBundle: WidgetBundle {
    var body: some Widget { MusicLiveActivity() }
}

struct MusicLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: MusicActivityAttributes.self) { context in
            HStack(spacing: 12) {
                Image(systemName: context.state.playing ? "waveform" : "pause.fill")
                    .foregroundStyle(Color(red: 0.031, green: 0.46, blue: 0.34))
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
                    Image(systemName: "waveform").foregroundStyle(Color(red: 0.031, green: 0.46, blue: 0.34)).padding(.leading, 6)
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
                            ProgressView(timerInterval: Date()...end, countsDown: false).tint(Color(red: 0.031, green: 0.46, blue: 0.34))
                        }
                        HStack(spacing: 44) {
                            Button(intent: PreviousTrackIntent()) { Image(systemName: "backward.end.fill").font(.title3) }.buttonStyle(.plain)
                            Button(intent: TogglePlayIntent()) { Image(systemName: context.state.playing ? "pause.fill" : "play.fill").font(.title2) }.buttonStyle(.plain)
                            Button(intent: NextTrackIntent()) { Image(systemName: "forward.end.fill").font(.title3) }.buttonStyle(.plain)
                        }
                    }.padding(.horizontal, 8)
                }
            } compactLeading: {
                Image(systemName: "waveform").foregroundStyle(Color(red: 0.031, green: 0.46, blue: 0.34))
            } compactTrailing: {
                Image(systemName: context.state.playing ? "pause.fill" : "play.fill")
            } minimal: {
                Image(systemName: "waveform").foregroundStyle(Color(red: 0.031, green: 0.46, blue: 0.34))
            }
        }
    }
}
