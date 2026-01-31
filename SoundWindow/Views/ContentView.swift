//
//  ContentView.swift
//  Sound Window
//
//  Single window content: visual layer + input capture. No toolbars or panels.
//  Window frame is an active input; size drives tempo, visibility drives ramp/decay.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var soundEngine = SoundEngine()

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Single visual layer: abstract, minimal, reacts to all inputs
                SoundVisualView(
                    windowSize: geo.size,
                    tempoBPM: appState.tempoBPM,
                    soundEnergy: appState.soundEnergy,
                    keyPressCount: appState.keyPressCount,
                    resizePulse: appState.resizePulse,
                    scrollIntensity: appState.scrollIntensity,
                    mouseGlow: appState.mouseGlow
                )

                // Invisible layer to capture keyboard, mouse, scroll (no clicks required)
                InputCaptureView(
                    onKeyDown: { keyCode in
                        appState.lastKeyCode = keyCode
                        appState.isKeyDown = true
                        soundEngine.triggerPercussive(keyCode: keyCode)
                        appState.soundEnergy = min(1, appState.soundEnergy + 0.3)
                        appState.triggerKeyPress() // Visual feedback: ripple
                    },
                    onKeyUp: {
                        appState.isKeyDown = false
                    },
                    onMouseMove: { velocity in
                        appState.mouseVelocity = min(1, velocity / 2000)
                        appState.updateMouseGlow(velocity: velocity) // Visual feedback: glow
                    },
                    onScroll: { delta in
                        appState.scrollAmount = min(1, max(0, appState.scrollAmount + delta * 0.01))
                        appState.updateScrollIntensity(delta: delta) // Visual feedback: wave
                    }
                )
            }
            .background(WindowSizeReader(size: Binding(get: { appState.windowSize }, set: { appState.windowSize = $0 })))
        }
        .onAppear {
            soundEngine.start()
            appState.startIdleDecay()
        }
        .onDisappear {
            appState.stopIdleDecay()
        }
        .onChange(of: scenePhase) { _, newPhase in
            appState.isWindowVisible = (newPhase == .active)
        }
        .onChange(of: appState.windowSize) { _, newSize in
            // Window size → tempo (handled in AppState.tempoBPM)
            appState.triggerResizePulse() // Visual feedback: pulse on resize
        }
        .onChange(of: appState.tempoBPM) { _, bpm in
            soundEngine.tempoBPM = bpm
        }
        .onChange(of: appState.mouseVelocity) { _, v in
            soundEngine.mouseVelocityNorm = v
        }
        .onChange(of: appState.scrollAmount) { _, s in
            soundEngine.scrollNorm = s
        }
        .onChange(of: appState.isKeyDown) { _, down in
            soundEngine.isKeyDown = down
        }
        .onChange(of: appState.isWindowVisible) { _, visible in
            soundEngine.isWindowVisible = visible
        }
        .onChange(of: appState.lastKeyCode) { _, _ in
            soundEngine.keyPitch = Float(220 * pow(2, Double(appState.lastKeyCode % 24) / 12))
        }
    }
}

/// Reads the window size from the view's frame and writes to binding
struct WindowSizeReader: View {
    @Binding var size: CGSize

    var body: some View {
        GeometryReader { geo in
            Color.clear
                .onChange(of: geo.size) { _, newSize in
                    size = newSize
                }
                .onAppear { size = geo.size }
        }
    }
}
