import ActivityKit
import Foundation

struct MusicActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var title: String
        var artist: String
        var playing: Bool
        var endDate: Date?
    }
}

#if !WIDGET
@available(iOS 17.0, *)
enum MusicActivity {
    private static var activity: Activity<MusicActivityAttributes>?
    static func sync(title: String, artist: String, playing: Bool, elapsed: Double, duration: Double) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        let end = (playing && duration > elapsed) ? Date().addingTimeInterval(duration - elapsed) : nil
        let state = MusicActivityAttributes.ContentState(title: title, artist: artist, playing: playing, endDate: end)
        if let activity {
            Task { await activity.update(ActivityContent(state: state, staleDate: nil)) }
        } else {
            activity = try? Activity.request(attributes: MusicActivityAttributes(), content: ActivityContent(state: state, staleDate: nil))
        }
    }
}
#endif
