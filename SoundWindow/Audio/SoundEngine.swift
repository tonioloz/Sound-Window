//
//  SoundEngine.swift
//  Sound Window
//
//  Minimal sound: (1) short percussive, (2) soft sustained tone, (3) light texture.
//  Delay + reverb so sounds stack and build atmosphere. Tempo from window size.
//

import AVFoundation

final class SoundEngine: ObservableObject {
    private let engine = AVAudioEngine()
    private let mainMixer: AVAudioMixerNode
    private var sourceNode: AVAudioSourceNode?
    private let delayNode = AVAudioUnitDelay()
    private let reverbNode = AVAudioUnitReverb()
    private var sampleRate: Double = 44100
    private var currentPhase: Double = 0
    private var percussivePhase: Double = 0
    private var percussiveAmp: Double = 0
    private var timeSincePercussive: Double = 100
    private var sustainedAmp: Double = 0
    private var noiseAmp: Double = 0
    private var filterCutoff: Float = 2000

    // External inputs (set from AppState on main thread; read in audio thread)
    var tempoBPM: Double = 60
    var mouseVelocityNorm: CGFloat = 0
    var scrollNorm: CGFloat = 0
    var keyPitch: Float = 440
    var isKeyDown: Bool = false
    var isWindowVisible: Bool = true

    init() {
        mainMixer = engine.mainMixerNode
        let reportedRate = mainMixer.outputFormat(forBus: 0).sampleRate
        // Use reported rate only if valid; otherwise fallback so we never pass 0 to AVAudioFormat
        sampleRate = (reportedRate > 0) ? reportedRate : 44100
    }

    func start() {
        // Delay and Reverb units on macOS require stereo (2 channels); mono causes SetFormat -10868
        guard let srcFormat = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 2) else { return }

        // Single source node: percussive + sustained + light noise in one callback
        sourceNode = AVAudioSourceNode { [weak self] _, _, frameCount, audioBufferList -> OSStatus in
            guard let self = self else { return noErr }
            let abl = UnsafeMutableAudioBufferListPointer(audioBufferList)
            let frames = Int(frameCount)
            let dt = 1.0 / self.sampleRate
            // Copy inputs once per buffer (minimise cross-thread reads)
            let bpm = self.tempoBPM
            let vel = self.mouseVelocityNorm
            let scroll = self.scrollNorm
            let pitch = self.keyPitch
            let keyDown = self.isKeyDown
            let visible = self.isWindowVisible

            for frame in 0..<frames {
                self.timeSincePercussive += dt
                var sample: Float = 0

                // 1) Short percussive: decay envelope since trigger, pitch from key
                if self.percussiveAmp > 0.0001 {
                    self.percussiveAmp = 0.6 * exp(-self.timeSincePercussive * 25)
                    self.percussivePhase += 2 * .pi * Double(pitch) * dt
                    sample += Float(sin(self.percussivePhase) * self.percussiveAmp * 0.3)
                }

                // 2) Soft sustained: key down or idle drone; gentle decay when window hidden
                let targetSustained = (keyDown ? 0.15 : 0.02) * (visible ? 1 : 0.3)
                self.sustainedAmp += (targetSustained - self.sustainedAmp) * 0.01
                self.currentPhase += 2 * .pi * 110 * dt
                sample += Float(sin(self.currentPhase) * self.sustainedAmp)

                // 3) Light texture: noise amount from scroll
                self.noiseAmp += (Double(scroll) * 0.1 - self.noiseAmp) * 0.02
                if self.noiseAmp > 0.0001 {
                    sample += Float((Double.random(in: -1...1) * self.noiseAmp))
                }

                for buffer in abl {
                    if let channelData = buffer.mData {
                        let ptr = channelData.assumingMemoryBound(to: Float.self)
                        ptr[frame] = sample
                    }
                }
            }
            return noErr
        }

        guard let sourceNode = sourceNode else { return }

        // Delay: repeats stack so each key hit adds to the atmosphere
        delayNode.delayTime = 0.52
        delayNode.feedback = 0.58
        delayNode.wetDryMix = 45
        engine.attach(delayNode)

        // Reverb: space so delayed hits blend into a pad
        reverbNode.loadFactoryPreset(.mediumHall)
        reverbNode.wetDryMix = 38
        engine.attach(reverbNode)

        engine.attach(sourceNode)
        engine.connect(sourceNode, to: delayNode, format: srcFormat)
        engine.connect(delayNode, to: reverbNode, format: srcFormat)
        engine.connect(reverbNode, to: mainMixer, format: srcFormat)

        // start() can throw Swift Error; on macOS it may also raise NSException (unhandled → _crashOnException:)
        do {
            try engine.start()
        } catch {
            #if DEBUG
            print("SoundEngine.start failed: \(error)")
            #endif
        }
    }

    /// Call when a key is pressed: trigger percussive with pitch from key code
    func triggerPercussive(keyCode: UInt16) {
        keyPitch = pitchFromKeyCode(keyCode)
        percussiveAmp = 0.6
        percussivePhase = 0
        timeSincePercussive = 0
    }

    private func pitchFromKeyCode(_ code: UInt16) -> Float {
        // Map key code to Hz (A4 = 440, spread around)
        let base: Float = 220
        let step = (Float(code) - 50).truncatingRemainder(dividingBy: 24)
        return base * pow(2, step / 12)
    }

    func stop() {
        engine.stop()
    }
}
