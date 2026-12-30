// Double-tap either Command key: play/pause.
// Idle cost: one listen-only flagsChanged tap. Nothing runs until a modifier key moves.
import Cocoa

func log(_ message: String) {
    FileHandle.standardError.write("\(Date().ISO8601Format()) \(message)\n".data(using: .utf8)!)
}

// media-control (ungive/mediaremote-adapter): a synthetic Play key can be intercepted by other utilities.
let mediaControl = ["/opt/homebrew/bin/media-control", "/usr/local/bin/media-control"]
    .first { FileManager.default.isExecutableFile(atPath: $0) }

func playPause() {
    guard let mediaControl else { return log("media-control not found: brew install media-control") }
    let process = Process()
    process.executableURL = URL(fileURLWithPath: mediaControl)
    process.arguments = ["toggle-play-pause"]
    do { try process.run() } catch { log("media-control: \(error)") }
}

let commandBits: [Int64: UInt64] = [55: 0x8, 54: 0x10] // key code to NX_DEVICE[LR]CMDKEYMASK

var doubleTap = DoubleTap()
var tap: CFMachPort?

/// Keys and clicks so far. A change means Command is being used for something else (Cmd+C, Cmd+click).
var inputCount: UInt32 {
    [CGEventType.keyDown, .leftMouseDown, .rightMouseDown]
        .reduce(0) { $0 &+ CGEventSource.counterForEventType(.hidSystemState, eventType: $1) }
}

func flagsChanged(_ type: CGEventType, _ event: CGEvent) {
    if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
        if let tap { CGEvent.tapEnable(tap: tap, enable: true) }
        return
    }
    let flags = event.flags
    let others: CGEventFlags = [.maskShift, .maskControl, .maskAlternate, .maskSecondaryFn]
    guard let bit = commandBits[event.getIntegerValueField(.keyboardEventKeycode)], flags.intersection(others).isEmpty,
          flags.rawValue & (0x18 & ~bit) == 0 else { return doubleTap.cancel() } // not both Commands
    let now = ProcessInfo.processInfo.systemUptime
    if flags.rawValue & bit != 0 {
        doubleTap.press(at: now, input: inputCount)
    } else if doubleTap.release(at: now, input: inputCount) {
        playPause()
    }
}

func start() {
    guard tap == nil, AXIsProcessTrusted() else { return }
    tap = CGEvent.tapCreate(
        tap: .cgSessionEventTap, place: .headInsertEventTap, options: .listenOnly,
        eventsOfInterest: 1 << CGEventType.flagsChanged.rawValue,
        callback: { _, type, event, _ in
            flagsChanged(type, event)
            return Unmanaged.passUnretained(event)
        }, userInfo: nil)
    guard let tap else { return log("could not create the event tap") }
    CFRunLoopAddSource(CFRunLoopGetMain(), CFMachPortCreateRunLoopSource(nil, tap, 0), .commonModes)
    log("ready")
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
// Accessibility granted later: the system announces it, so there is nothing to poll.
DistributedNotificationCenter.default().addObserver(forName: .init("com.apple.accessibility.api"), object: nil, queue: .main) { _ in
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { start() }
}
if !AXIsProcessTrustedWithOptions([kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary) {
    log("waiting for Accessibility")
}
start()
app.run()
