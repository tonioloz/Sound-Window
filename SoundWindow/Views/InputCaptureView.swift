//
//  InputCaptureView.swift
//  Sound Window
//
//  Captures key down/up, mouse movement (velocity), and scroll.
//  No mouse clicks required. Uses AppKit for native event handling.
//

import SwiftUI
import AppKit

struct InputCaptureView: View {
    var onKeyDown: (UInt16) -> Void
    var onKeyUp: () -> Void
    var onMouseMove: (CGFloat) -> Void
    var onScroll: (CGFloat) -> Void

    var body: some View {
        InputCaptureNSView(
            onKeyDown: onKeyDown,
            onKeyUp: onKeyUp,
            onMouseMove: onMouseMove,
            onScroll: onScroll
        )
    }
}

struct InputCaptureNSView: NSViewRepresentable {
    var onKeyDown: (UInt16) -> Void
    var onKeyUp: () -> Void
    var onMouseMove: (CGFloat) -> Void
    var onScroll: (CGFloat) -> Void

    func makeNSView(context: Context) -> InputCaptureHostView {
        let v = InputCaptureHostView()
        v.onKeyDown = onKeyDown
        v.onKeyUp = onKeyUp
        v.onMouseMove = onMouseMove
        v.onScroll = onScroll
        return v
    }

    func updateNSView(_ nsView: InputCaptureHostView, context: Context) {
        nsView.onKeyDown = onKeyDown
        nsView.onKeyUp = onKeyUp
        nsView.onMouseMove = onMouseMove
        nsView.onScroll = onScroll
    }
}

final class InputCaptureHostView: NSView {
    override var acceptsFirstResponder: Bool { true }

    var onKeyDown: (UInt16) -> Void = { _ in }
    var onKeyUp: () -> Void = { }
    var onMouseMove: (CGFloat) -> Void = { _ in }
    var onScroll: (CGFloat) -> Void = { _ in }

    private var lastMouseLocation: NSPoint?
    private var lastMouseTime: TimeInterval = 0

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        // Defer first-responder so the window is fully ready (avoids exceptions in some macOS versions)
        DispatchQueue.main.async { [weak self] in
            guard let self = self, self.window != nil else { return }
            self.window?.makeFirstResponder(self)
        }
        updateTrackingAreas()
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        for existing in trackingAreas {
            removeTrackingArea(existing)
        }
        let options: NSTrackingArea.Options = [.activeAlways, .mouseMoved, .inVisibleRect]
        addTrackingArea(NSTrackingArea(rect: bounds, options: options, owner: self, userInfo: nil))
    }

    override func keyDown(with event: NSEvent) {
        onKeyDown(event.keyCode)
    }

    override func keyUp(with event: NSEvent) {
        onKeyUp()
    }

    override func mouseMoved(with event: NSEvent) {
        let loc = event.locationInWindow
        let now = event.timestamp
        if let last = lastMouseLocation, lastMouseTime > 0 {
            let dx = loc.x - last.x
            let dy = loc.y - last.y
            let dt = now - lastMouseTime
            let speed = dt > 0 ? sqrt(dx*dx + dy*dy) / CGFloat(dt) : 0
            onMouseMove(speed)
        }
        lastMouseLocation = loc
        lastMouseTime = now
    }

    override func scrollWheel(with event: NSEvent) {
        onScroll(event.scrollingDeltaY)
    }
}
