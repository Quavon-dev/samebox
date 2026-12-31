import SwiftUI

@main
struct SameboxApp: App {
    init() {
        Host.shared.open = { UIApplication.shared.open(URL(string: $0)!) }
        Host.shared.busy = Awake.shared.set
    }

    var body: some Scene { WindowGroup { Screen().ignoresSafeArea() } }
}

@MainActor
final class Awake {
    static let shared = Awake()
    private var spare = UIBackgroundTaskIdentifier.invalid

    func set(_ on: Bool) {
        UIApplication.shared.isIdleTimerDisabled = on
        if on, spare == .invalid { spare = UIApplication.shared.beginBackgroundTask { self.rest() } }
        if !on { rest() }
    }

    private func rest() {
        UIApplication.shared.endBackgroundTask(spare)
        spare = .invalid
    }
}

struct Screen: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIViewController { Host.shared.screen }
    func updateUIViewController(_ screen: UIViewController, context: Context) {}
}
