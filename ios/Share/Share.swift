import UIKit

@objc(Share)
final class Share: UIViewController {
    private static var sending: DispatchSemaphore?

    override func viewDidLoad() {
        super.viewDidLoad()
        isModalInPresentation = true
        let screen = Host.shared.screen
        addChild(screen)
        screen.view.frame = view.bounds
        screen.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(screen.view)
        screen.didMove(toParent: self)
        Host.shared.busy = { on in
            guard on != (Self.sending != nil) else { return }
            Self.sending?.signal()
            Self.sending = on ? DispatchSemaphore(value: 0) : nil
            guard let end = Self.sending else { return }
            DispatchQueue.global().async { ProcessInfo.processInfo.performExpiringActivity(withReason: "Sending") { expired in if expired { end.signal() } else { end.wait() } } }
        }
        Host.shared.finish = { [weak self] in self?.extensionContext?.completeRequest(returningItems: nil) }
        Host.shared.share((extensionContext?.inputItems as? [NSExtensionItem] ?? []).flatMap { $0.attachments ?? [] })
    }
}
