import PhotosUI
import QuickLook

enum Event: Int32 { case start = 1, active, visible, preparing, picked, note, peer, gone, ask, expired, arrived, code, over, dark, sending, receiving, share, names, guest, left }

@MainActor
final class Host: NSObject {
    static let shared = Host()
    private nonisolated static let temporary = URL.temporaryDirectory.path
    private static let inbox = URL.applicationSupportDirectory.appending(path: "in").path

    let screen: UIViewController
    private let saved: URL
    private var queue: [(Event, UInt32, Data)] = []
    private var waiting = false
    private var door: Door?
    private var search: Search?
    private var calls: [UInt32: Call] = [:]
    private var guests: UInt32 = 0
    private var lines: [UInt32: Call] = [:]
    private var working = 0
    var busy: (Bool) -> Void = { _ in }
    var open: (String) -> Void = { _ in }
    var finish: () -> Void = {}
    private var shown: URL?
    private var choice: Task<Void, Never>?

    final class Call { var fd: Int32 = -1, stopped = false, running = false, busy = false }

    override private init() {
        let support = URL.applicationSupportDirectory
        try? FileManager.default.createDirectory(atPath: Self.inbox, withIntermediateDirectories: true)
        let limit = Date(timeIntervalSinceNow: Bundle.main.bundlePath.hasSuffix(".appex") ? -86400 : 0)
        for old in (try? FileManager.default.contentsOfDirectory(at: .temporaryDirectory, includingPropertiesForKeys: [.creationDateKey])) ?? [] {
            if let made = try? old.resourceValues(forKeys: [.creationDateKey]).creationDate, made < limit { try? FileManager.default.removeItem(at: old) }
        }
        saved = (FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.de.quavon.samebox") ?? support).appending(path: "name")
        screen = BloodViewController(snapshotURL: saved)
        super.init()
        post(.start, 0, Data("\(URL.documentsDirectory.path)\0\(Self.inbox)\0\(UIDevice.current.name)".utf8))
        screen.registerForTraitChanges([UITraitUserInterfaceStyle.self]) { (screen: UIViewController, _) in Host.shared.shade(screen) }
        let center = NotificationCenter.default
        center.addObserver(self, selector: #selector(wake), name: UIApplication.didBecomeActiveNotification, object: nil)
        center.addObserver(self, selector: #selector(sleep), name: UIApplication.didEnterBackgroundNotification, object: nil)
    }

    @objc private func wake() { shade(screen); if door == nil { start() } }
    private func start() { post(.names, 0, names); post(.active) }
    private var names: Data { (try? Data(contentsOf: saved)) ?? Data() }
    @objc private func sleep() { (door, search) = (nil, nil) }

    private func shade(_ screen: UIViewController) { post(.dark, screen.traitCollection.userInterfaceStyle == .dark ? 1 : 0) }

    func post(_ event: Event, _ id: UInt32 = 0, _ text: Data = Data()) {
        queue.append((event, id, text))
        drain()
    }

    private func drain() {
        while let (event, id, text) = queue.first {
            guard let surface = screen.view.subviews.first,
                  ![.arrived, .over].contains(event) || surface.send(512, mods: 0, a: Event.names.rawValue, b: 0, text: names),
                  surface.send(512, mods: 0, a: event.rawValue, b: Int32(bitPattern: id), text: text) else {
                if !waiting { waiting = true; DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { self.waiting = false; self.drain() } }
                return
            }
            queue.removeFirst()
        }
    }

    func act(_ what: UInt32, _ id: UInt32, _ text: Data) {
        let cut = text.firstIndex(of: 0) ?? text.endIndex
        let (first, rest) = (String(decoding: text[..<cut], as: UTF8.self), Data(text[cut...].dropFirst()))
        switch what {
        case 1:
            door = Door(as: first, notes: rest, failed: { [weak self] in self?.door = nil; self?.post(.visible, 0) }) { [weak self] fd, from in self?.welcome(fd, from) ?? { _ = close(fd) }() }
            search?.own = door?.name
            post(.visible, door == nil ? 0 : 1)
        case 2:
            if !first.isEmpty, let line = lines[id], !line.busy { line.busy = true; work(1) }
            Answers.give(id, !first.isEmpty)
        case 12: receive(id)
        case 13: if let line = lines[id] { shutdown(line.fd, SHUT_RDWR); if !line.running { close(line.fd); lines[id] = nil } }
        case 14: clear()
        case 3: if id == 2 { choice?.cancel(); choice = nil; post(.preparing, 0) } else { pick(photos: id == 1) }
        case 4: search = Search(own: door?.name)
        case 5: send(id, to: first, rest)
        case 10: Answers.give(Answers.sending + id, true)
        case 6:
            Answers.give(Answers.sending + id, false)
            if let call = calls[id] { call.stopped = true; if call.fd >= 0 { shutdown(call.fd, SHUT_RDWR) } }
        case 7:
            let file = URL(filePath: first, directoryHint: .checkFileSystem)
            if file.hasDirectoryPath { open("shareddocuments" + file.absoluteString.dropFirst(4)) } else { preview(file) }
        case 8: present(UIActivityViewController(activityItems: [URL(filePath: first)], applicationActivities: nil))
        case 9: open(UIApplication.openSettingsURLString)
        case 11: (search, _) = (nil, finish())
        default: break
        }
    }

    func share(_ items: [NSItemProvider]) {
        shade(screen)
        post(.share)
        start()
        load(items)
    }

    private func clear() {
        var top = screen.presentedViewController
        while let sheet = top { if sheet is UIActivityViewController { return }; top = sheet.presentedViewController }
        screen.dismiss(animated: true)
    }

    private func present(_ sheet: UIViewController) {
        guard screen.presentedViewController == nil else { return }
        if let bubble = sheet.popoverPresentationController {
            bubble.sourceView = screen.view
            bubble.sourceRect = CGRect(x: screen.view.bounds.midX, y: screen.view.bounds.midY, width: 0, height: 0)
            bubble.permittedArrowDirections = []
        }
        screen.present(sheet, animated: true)
    }

    private func work(_ more: Int) {
        working += more
        busy(working > 0)
    }

    private func run(_ event: Event, _ id: UInt32, _ after: String, done: @escaping () -> Void, _ body: @escaping () -> Void) {
        let thread = Thread {
            _ = blood_thread_enter()
            body()
            let failed = blood_last_trap_code() != 0
            blood_thread_leave()
            DispatchQueue.main.async {
                if failed { self.post(event, id, Data("something went wrong\0\(after)".utf8)) }
                done()
            }
        }
        thread.stackSize = 4 << 20
        thread.start()
    }

    private func welcome(_ fd: Int32, _ from: String) {
        guard lines.count < 8 else { close(fd); return }
        guests += 1
        let line = Call()
        line.fd = fd
        lines[guests] = line
        post(.guest, guests, Data(from.utf8))
    }

    private func receive(_ id: UInt32) {
        guard let line = lines[id] else { return }
        let (own, to) = (dup(line.fd), "\(Self.inbox)/\(UUID().uuidString)")
        line.running = true
        run(.arrived, id, to, done: {
            close(line.fd)
            self.lines[id] = nil
            _ = Answers.take(id)
            self.post(.left, id)
            if line.busy { self.work(-1) }
        }) { let to = Array(to.utf8); samebox_receive(id, own, to, to.count) }
    }

    private func send(_ id: UInt32, to peer: String, _ text: Data) {
        let call = Call()
        calls[id] = call
        let addresses = search?.addresses(peer) ?? []
        work(1)
        run(.over, id, "", done: { if call.fd >= 0 { close(call.fd) }; self.calls[id] = nil; self.work(-1) }) {
            let fd = dial(addresses)
            guard let fd else { DispatchQueue.main.async { self.post(.over, id, Data("could not connect".utf8)) }; return }
            DispatchQueue.main.sync { call.fd = dup(fd); if call.stopped { shutdown(fd, SHUT_RDWR) } }
            let text = Array(text)
            samebox_send(id, fd, text, text.count)
        }
    }
}

extension Host: PHPickerViewControllerDelegate, UIDocumentPickerDelegate {
    private func pick(photos: Bool) {
        if photos {
            var wish = PHPickerConfiguration()
            wish.selectionLimit = 0
            wish.preferredAssetRepresentationMode = .current
            let picker = PHPickerViewController(configuration: wish)
            picker.delegate = self
            present(picker)
        } else {
            let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.item, .folder])
            picker.allowsMultipleSelection = true
            picker.delegate = self
            present(picker)
        }
    }

    private func chosen(_ paths: [String]) { post(.picked, 0, Data(paths.joined(separator: "\0").utf8)) }

    func documentPicker(_ picker: UIDocumentPickerViewController, didPickDocumentsAt files: [URL]) { if !files.isEmpty { gather(files, Self.borrowed) } }

    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        if !results.isEmpty { load(results.map(\.itemProvider)) }
    }

    private func load(_ items: [NSItemProvider]) { gather(items, copied) }

    private func gather<Item>(_ items: [Item], _ copied: @escaping (Item) async throws -> String) {
        post(.preparing, 1)
        choice?.cancel()
        choice = Task { @MainActor in
            var paths: [String] = []
            do {
                for item in items { paths.append(try await copied(item)); try Task.checkCancellation() }
                chosen(paths)
            } catch {
                paths.forEach { try? FileManager.default.removeItem(atPath: $0) }
                if !Task.isCancelled { post(.note, 0, Data("This cannot be sent: \(error.localizedDescription)".utf8)) }
            }
        }
    }

    private nonisolated static func copy(_ file: URL) throws -> String {
        let folder = "\(temporary)/\(UUID().uuidString)"
        try FileManager.default.createDirectory(atPath: folder, withIntermediateDirectories: true)
        let to = "\(folder)/\(file.lastPathComponent)"
        do { try FileManager.default.copyItem(atPath: file.path, toPath: to) } catch { try? FileManager.default.removeItem(atPath: folder); throw error }
        return to
    }

    private nonisolated static func borrowed(_ file: URL) async throws -> String {
        let open = file.startAccessingSecurityScopedResource()
        defer { if open { file.stopAccessingSecurityScopedResource() } }
        var (failed, copied): (NSError?, Result<String, Error>?)
        NSFileCoordinator().coordinate(readingItemAt: file, error: &failed) { file in copied = Result { try copy(file) } }
        guard let copied else { throw failed ?? CocoaError(.fileReadUnknown) }
        return try copied.get()
    }

    private func copied(_ item: NSItemProvider) async throws -> String {
        let types = item.registeredTypeIdentifiers.filter { UTType($0)?.conforms(to: .url) != true }
        let type = types.first { UTType($0).map { $0.conforms(to: .image) || $0.conforms(to: .movie) } ?? false } ?? types.first ?? UTType.item.identifier
        return try await withCheckedThrowingContinuation { done in
            let keep = { (file: URL?, error: Error?) in
                done.resume(with: Result {
                    guard let file, file.isFileURL else { throw error ?? CocoaError(.fileReadUnknown) }
                    return try Self.copy(file)
                })
            }
            _ = types.isEmpty ? item.loadObject(ofClass: URL.self, completionHandler: keep) : item.loadFileRepresentation(forTypeIdentifier: type, completionHandler: keep)
        }
    }
}

extension Host: QLPreviewControllerDataSource {
    private func preview(_ file: URL) {
        shown = file
        let viewer = QLPreviewController()
        viewer.dataSource = self
        present(viewer)
    }

    func numberOfPreviewItems(in controller: QLPreviewController) -> Int { shown == nil ? 0 : 1 }
    func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem { shown! as NSURL }
}

enum Answers {
    static let sending: UInt32 = 1 << 31
    private static let lock = NSCondition()
    private static var given: [UInt32: Bool] = [:]

    static func give(_ id: UInt32, _ yes: Bool) { lock.withLock { given[id] = yes; lock.broadcast() } }

    static func take(_ id: UInt32) -> Bool? { lock.withLock { given.removeValue(forKey: id) } }

    static func wait(_ id: UInt32) -> Bool? {
        lock.withLock {
            let end = Date(timeIntervalSinceNow: 50)
            while given[id] == nil, lock.wait(until: end) {}
            return given.removeValue(forKey: id)
        }
    }
}

private func data(_ at: UnsafePointer<UInt8>?, _ size: Int) -> Data { at.map { Data(bytes: $0, count: size) } ?? Data() }

@_cdecl("samebox_answer")
func sameboxAnswer(_ id: UInt32) -> UInt32 { Answers.take(id).map { $0 ? 1 : 2 } ?? 0 }

@_cdecl("samebox_sure")
func sameboxSure(_ turn: UInt32) -> Bool { Answers.wait(Answers.sending + turn) ?? false }

@_cdecl("samebox_tell")
func sameboxTell(_ what: UInt32, _ id: UInt32, _ text: UnsafePointer<UInt8>?, _ size: Int) {
    let text = data(text, size)
    DispatchQueue.main.async { Host.shared.post(Event(rawValue: Int32(what))!, id, text) }
}

@_cdecl("samebox_act")
func sameboxAct(_ what: UInt32, _ id: UInt32, _ text: UnsafePointer<UInt8>?, _ size: Int) {
    let text = data(text, size)
    DispatchQueue.main.async { Host.shared.act(what, id, text) }
}
