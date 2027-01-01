import ActivityKit
import Foundation
#if !WIDGET
import UIKit
#endif

struct MusicActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var title: String
        var artist: String
        var playing: Bool
        var endDate: Date?
        var cover: String?
    }
}

#if !WIDGET
@available(iOS 17.0, *)
enum MusicActivity {
    private static var activity: Activity<MusicActivityAttributes>?
    static func sync(title: String, artist: String, playing: Bool, elapsed: Double, duration: Double, cover: String? = nil) {
        if UIApplication.shared.applicationState == .active { end(); return }
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        let end = (playing && duration > elapsed) ? Date().addingTimeInterval(duration - elapsed) : nil
        let state = MusicActivityAttributes.ContentState(title: title, artist: artist, playing: playing, endDate: end, cover: cover)
        if let activity {
            Task { await activity.update(ActivityContent(state: state, staleDate: nil)) }
        } else {
            activity = try? Activity.request(attributes: MusicActivityAttributes(), content: ActivityContent(state: state, staleDate: nil))
        }
    }
    static func end() {
        guard let activity else { return }
        self.activity = nil
        Task { await activity.end(nil, dismissalPolicy: .immediate) }
    }
}
#endif
