//
//  AppState.swift
//  Sound Window
//
//  Central state: window size → tempo, visibility → ramp/decay.
//  All inputs (keyboard, mouse, scroll, resize) flow through here to the sound engine.
//

import SwiftUI
import Combine

/// Global app state: window dimensions, visibility, and derived tempo.
/// Tempo is emergent from window size (larger window → slower tempo).
final class AppState: ObservableObject {
    private var decayTimer: Timer?
    private let decayInterval: TimeInterval = 0.05
    // Window size in points; used to compute tempo (width * height → slower when larger)
    @Published var windowSize: CGSize = CGSize(width: 500, height: 400)

    // Window is visible (not minimised or closed); drives audio ramp vs decay
    @Published var isWindowVisible: Bool = true

    // Normalised 0...1: mouse velocity magnitude for filter/amplitude
    @Published var mouseVelocity: CGFloat = 0

    // Scroll accumulation for texture/reverb (normalised)
    @Published var scrollAmount: CGFloat = 0

    // Last key code for pitch derivation when key is pressed
    @Published var lastKeyCode: UInt16 = 0

    // Whether a key is currently down (for sustained tone or one-shot percussive)
    @Published var isKeyDown: Bool = false

    // Sound energy 0...1 for visuals (smoothed)
    @Published var soundEnergy: CGFloat = 0

    // MARK: - Visual feedback triggers (each action produces distinct visual response)

    // Key press ripple: increments on each key press, triggers ripple animation
    @Published var keyPressCount: Int = 0

    // Resize pulse: 0...1, spikes when window resizes, decays over time
    @Published var resizePulse: CGFloat = 0

    // Scroll intensity: 0...1, immediate response to scroll delta magnitude
    @Published var scrollIntensity: CGFloat = 0

    // Mouse glow: 0...1, tracks mouse movement intensity for glow effect
    @Published var mouseGlow: CGFloat = 0

    /// Trigger a key press visual feedback
    func triggerKeyPress() {
        keyPressCount += 1
    }

    /// Trigger a resize pulse
    func triggerResizePulse() {
        resizePulse = 1.0
    }

    /// Update scroll intensity (called on each scroll event)
    func updateScrollIntensity(delta: CGFloat) {
        scrollIntensity = min(1, scrollIntensity + abs(delta) * 0.05)
    }

    /// Update mouse glow based on velocity
    func updateMouseGlow(velocity: CGFloat) {
        mouseGlow = min(1, velocity / 1500)
    }

    // Current BPM derived from window size (larger → slower)
    var tempoBPM: Double {
        let area = windowSize.width * windowSize.height
        // Map area to BPM: small window → fast (e.g. 120), large → slow (e.g. 40)
        let minArea: CGFloat = 200 * 150
        let maxArea: CGFloat = 1200 * 900
        let t = min(max((area - minArea) / (maxArea - minArea), 0), 1)
        return 120 - t * 80 // 120 BPM (small) down to 40 BPM (large)
    }

    /// Start idle decay: sound energy and scroll amount slowly decay when no interaction
    func startIdleDecay() {
        decayTimer?.invalidate()
        decayTimer = Timer.scheduledTimer(withTimeInterval: decayInterval, repeats: true) { [weak self] _ in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.soundEnergy *= 0.995
                self.scrollAmount *= 0.998
                self.mouseVelocity *= 0.95
                // Decay visual feedback values
                self.resizePulse *= 0.92
                self.scrollIntensity *= 0.9
                self.mouseGlow *= 0.93
            }
        }
        decayTimer?.tolerance = 0.02
        if let t = decayTimer { RunLoop.main.add(t, forMode: .common) }
    }

    func stopIdleDecay() {
        decayTimer?.invalidate()
        decayTimer = nil
    }
}
