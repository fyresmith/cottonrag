import AppKit

/// A space that is always shown and never slides. Backdrop layers lose their filter when macOS
/// moves them in a swipe between Spaces. SkyLight is private, so `hold` does nothing without it.
enum FixedSpace {
    private typealias Connection = @convention(c) () -> Int32
    private typealias Create = @convention(c) (Int32, Int32, CFDictionary?) -> UInt64
    private typealias Show = @convention(c) (Int32, CFArray) -> Void
    private typealias Move = @convention(c) (Int32, UInt64, CFArray, Int32) -> Void

    static let hold: (NSWindow) -> Void = {
        guard let connection = find("SLSMainConnectionID", Connection.self),
            let create = find("SLSSpaceCreate", Create.self),
            let show = find("SLSShowSpaces", Show.self),
            let move = find("SLSSpaceAddWindowsAndRemoveFromSpaces", Move.self)
        else { return { _ in } }
        let id = connection(), space = create(id, 1, nil), everyOtherSpace: Int32 = 7
        guard space != 0 else { return { _ in } }
        show(id, [space] as CFArray)
        return { move(id, space, [$0.windowNumber] as CFArray, everyOtherSpace) }
    }()

    private static func find<T>(_ name: String, _: T.Type) -> T? {
        dlsym(UnsafeMutableRawPointer(bitPattern: -2), name).map { unsafeBitCast($0, to: T.self) }
    }
}
