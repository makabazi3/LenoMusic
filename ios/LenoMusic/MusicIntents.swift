import AppIntents
import Foundation

struct TogglePlayIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "播放/暂停"
    func perform() async throws -> some IntentResult {
        #if !WIDGET
        await MainActor.run { Player.shared?.toggle() }
        #endif
        return .result()
    }
}
struct PreviousTrackIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "上一首"
    func perform() async throws -> some IntentResult {
        #if !WIDGET
        await MainActor.run { Player.shared?.skip(-1) }
        #endif
        return .result()
    }
}
struct NextTrackIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "下一首"
    func perform() async throws -> some IntentResult {
        #if !WIDGET
        await MainActor.run { Player.shared?.skip(1) }
        #endif
        return .result()
    }
}
