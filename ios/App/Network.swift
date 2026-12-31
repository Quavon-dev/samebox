import Foundation

let kind = "_FC9F5ED42C8A._tcp."

final class Door: NSObject, NetServiceDelegate {
    private let source: DispatchSourceRead
    private let service: NetService
    private let failed: () -> Void
    let name: String

    init?(as name: String, notes: Data, failed: @escaping () -> Void, guest: @escaping (Int32, String) -> Void) {
        let fd = socket(AF_INET6, SOCK_STREAM, 0)
        guard fd >= 0 else { return nil }
        var (off, at, size) = (Int32(0), sockaddr_in6(), socklen_t(MemoryLayout<sockaddr_in6>.size))
        at.sin6_len = UInt8(size)
        at.sin6_family = sa_family_t(AF_INET6)
        setsockopt(fd, IPPROTO_IPV6, IPV6_V6ONLY, &off, socklen_t(MemoryLayout<Int32>.size))
        let ready = withUnsafeMutablePointer(to: &at) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) { bind(fd, $0, size) == 0 && listen(fd, 8) == 0 && getsockname(fd, $0, &size) == 0 }
        }
        guard ready, fcntl(fd, F_SETFL, O_NONBLOCK) == 0 else { close(fd); return nil }
        (self.name, self.failed) = (name, failed)
        service = NetService(domain: "", type: kind, name: name, port: Int32(UInt16(bigEndian: at.sin6_port)))
        service.setTXTRecord(notes)
        source = DispatchSource.makeReadSource(fileDescriptor: fd, queue: .main)
        super.init()
        service.delegate = self
        source.setEventHandler {
            var (at, size) = (sockaddr_storage(), socklen_t(MemoryLayout<sockaddr_storage>.size))
            let side = withUnsafeMutablePointer(to: &at) { $0.withMemoryRebound(to: sockaddr.self, capacity: 1) { accept(fd, $0, &size) } }
            if side >= 0 { quiet(side); guest(side, place(withUnsafeBytes(of: at) { Data($0.prefix(Int(size))) })) }
        }
        source.setCancelHandler { close(fd) }
        source.resume()
        service.publish()
    }

    func netService(_ sender: NetService, didNotPublish error: [String: NSNumber]) { failed() }

    deinit { service.stop(); source.cancel() }
}

private func quiet(_ fd: Int32) {
    var on: Int32 = 1
    setsockopt(fd, SOL_SOCKET, SO_NOSIGPIPE, &on, socklen_t(MemoryLayout<Int32>.size))
}

private func place(_ address: Data) -> String {
    var text = [CChar](repeating: 0, count: Int(NI_MAXHOST))
    let failed = address.withUnsafeBytes { getnameinfo($0.baseAddress?.assumingMemoryBound(to: sockaddr.self), socklen_t(address.count), &text, socklen_t(text.count), nil, 0, NI_NUMERICHOST) }
    let name = String(cString: text)
    return failed != 0 ? "" : name.hasPrefix("::ffff:") ? String(name.dropFirst(7)) : name
}

func dial(_ addresses: [Data]) -> Int32? {
    for address in addresses {
        let fd = address.withUnsafeBytes { (at: UnsafeRawBufferPointer) -> Int32 in
            guard let to = at.baseAddress?.assumingMemoryBound(to: sockaddr.self) else { return -1 }
            let fd = socket(Int32(to.pointee.sa_family), SOCK_STREAM, 0)
            guard fd >= 0 else { return -1 }
            quiet(fd)
            _ = fcntl(fd, F_SETFL, O_NONBLOCK)
            if connect(fd, to, socklen_t(at.count)) == 0 { return fd }
            var (wait, failed, size) = (pollfd(fd: fd, events: Int16(POLLOUT), revents: 0), Int32(0), socklen_t(MemoryLayout<Int32>.size))
            if errno == EINPROGRESS, poll(&wait, 1, 5000) == 1, getsockopt(fd, SOL_SOCKET, SO_ERROR, &failed, &size) == 0, failed == 0 { return fd }
            close(fd)
            return -1
        }
        if fd >= 0 { return fd }
    }
    return nil
}

private func same(_ a: String, _ b: String?) -> Bool { b.map { a.utf8.elementsEqual($0.utf8) } ?? false }

final class Search: NSObject, NetServiceBrowserDelegate, NetServiceDelegate {
    private let browser = NetServiceBrowser()
    var own: String?
    private var services: [NetService] = []

    init(own: String?) {
        self.own = own
        super.init()
        browser.delegate = self
        browser.searchForServices(ofType: kind, inDomain: "local.")
    }

    deinit { browser.stop(); services.forEach { $0.stop(); $0.stopMonitoring() } }

    func addresses(_ name: String) -> [Data] { services.first { same($0.name, name) }.map { sole($0).map { [$0] } ?? $0.addresses ?? [] } ?? [] }

    private func sole(_ service: NetService) -> Data? {
        let all = (service.addresses ?? []).filter { $0.count == MemoryLayout<sockaddr_in>.size }
        return all.count == 1 ? all[0] : nil
    }

    private func tell(_ service: NetService) {
        guard service.addresses?.isEmpty == false, let notes = service.txtRecordData() else { return }
        let text = Data("\(service.name)\0\(sole(service).map(place) ?? "")\0".utf8) + notes
        MainActor.assumeIsolated { Host.shared.post(.peer, 0, text) }
    }

    func netServiceBrowser(_ browser: NetServiceBrowser, didNotSearch error: [String: NSNumber]) { MainActor.assumeIsolated { Host.shared.post(.visible, 0) } }

    func netServiceBrowser(_ browser: NetServiceBrowser, didFind service: NetService, moreComing: Bool) {
        guard !same(service.name, own), services.count < 64 else { return }
        services.append(service)
        service.delegate = self
        service.resolve(withTimeout: 5)
        service.startMonitoring()
    }

    func netServiceBrowser(_ browser: NetServiceBrowser, didRemove service: NetService, moreComing: Bool) {
        services.removeAll { $0 == service }
        let name = Data(service.name.utf8)
        MainActor.assumeIsolated { Host.shared.post(.gone, 0, name) }
    }

    func netService(_ sender: NetService, didNotResolve error: [String: NSNumber]) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in if self?.services.contains(sender) == true { sender.resolve(withTimeout: 5) } }
    }

    func netServiceDidResolveAddress(_ sender: NetService) { tell(sender) }
    func netService(_ sender: NetService, didUpdateTXTRecord data: Data) { tell(sender) }
}
