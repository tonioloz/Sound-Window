//
//  SoundVisualView.swift
//  Sound Window
//
//  Visual: Blend of macOS glass aesthetic + Teenage Engineering style.
//  - Frosted glass base (macOS native)
//  - Vibrant accent colors: orange, yellow, coral (TE signature)
//  - Geometric shapes, subtle grid pattern
//  - Each interaction has colorful, distinct feedback
//

import SwiftUI

// MARK: - Color palette (Teenage Engineering inspired)

private enum TEColors {
    // Primary accent: TE signature orange
    static let orange = Color(red: 1.0, green: 0.45, blue: 0.2)
    // Secondary: warm yellow
    static let yellow = Color(red: 1.0, green: 0.85, blue: 0.3)
    // Tertiary: soft coral/salmon
    static let coral = Color(red: 1.0, green: 0.55, blue: 0.5)
    // Cool accent: muted teal
    static let teal = Color(red: 0.4, green: 0.75, blue: 0.75)
    // Neutral: off-white
    static let offWhite = Color(red: 0.96, green: 0.94, blue: 0.92)
    // Dark: charcoal
    static let charcoal = Color(red: 0.15, green: 0.15, blue: 0.15)
}

// MARK: - Frosted glass background (vibrancy effect)

private struct FrostedBackground: View {
    var body: some View {
        VisualEffectBlur(material: .hudWindow, blendingMode: .behindWindow)
    }
}

private struct VisualEffectBlur: NSViewRepresentable {
    var material: NSVisualEffectView.Material
    var blendingMode: NSVisualEffectView.BlendingMode

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = .active
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blendingMode
    }
}

// MARK: - Subtle dot grid (TE industrial look)

private struct DotGrid: View {
    let opacity: Double

    var body: some View {
        Canvas { context, size in
            let spacing: CGFloat = 24
            let dotRadius: CGFloat = 1.0

            for x in stride(from: spacing, to: size.width, by: spacing) {
                for y in stride(from: spacing, to: size.height, by: spacing) {
                    context.fill(
                        Path(ellipseIn: CGRect(x: x - dotRadius, y: y - dotRadius, width: dotRadius * 2, height: dotRadius * 2)),
                        with: .color(Color.primary.opacity(opacity))
                    )
                }
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Key press ripple (colorful expanding rings)

private struct ColorRipple: View {
    let id: Int
    let windowSize: CGSize
    let color: Color
    @State private var scale: CGFloat = 0.05
    @State private var opacity: Double = 0.8
    @State private var lineWidth: CGFloat = 4

    var body: some View {
        let maxDim = max(windowSize.width, windowSize.height) * 1.4
        Circle()
            .strokeBorder(color, lineWidth: lineWidth)
            .frame(width: maxDim, height: maxDim)
            .scaleEffect(scale)
            .opacity(opacity)
            .onAppear {
                withAnimation(.easeOut(duration: 0.7)) {
                    scale = 1.0
                    opacity = 0.0
                    lineWidth = 1
                }
            }
    }
}

private struct RippleLayer: View {
    let keyPressCount: Int
    let windowSize: CGSize
    @State private var ripples: [(id: Int, color: Color)] = []

    // Cycle through TE colors for each key press
    private let colors: [Color] = [TEColors.orange, TEColors.yellow, TEColors.coral, TEColors.teal]

    var body: some View {
        ZStack {
            ForEach(ripples, id: \.id) { ripple in
                ColorRipple(id: ripple.id, windowSize: windowSize, color: ripple.color)
            }
        }
        .onChange(of: keyPressCount) { _, newCount in
            let color = colors[newCount % colors.count]
            let newRipple = (id: newCount, color: color)
            ripples.append(newRipple)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                ripples.removeAll { $0.id == newCount }
            }
        }
    }
}

// MARK: - Mouse glow (warm orange/yellow gradient)

private struct MouseGlowLayer: View {
    let intensity: CGFloat
    let windowSize: CGSize

    var body: some View {
        let glowSize = min(windowSize.width, windowSize.height) * (0.5 + intensity * 0.4)
        ZStack {
            // Outer yellow halo
            RadialGradient(
                colors: [
                    TEColors.yellow.opacity(0.2 * intensity),
                    Color.clear
                ],
                center: .center,
                startRadius: 0,
                endRadius: glowSize * 0.6
            )
            .frame(width: glowSize * 1.2, height: glowSize * 1.2)
            .blur(radius: 40)

            // Inner orange core
            RadialGradient(
                colors: [
                    TEColors.orange.opacity(0.35 * intensity),
                    Color.clear
                ],
                center: .center,
                startRadius: 0,
                endRadius: glowSize * 0.4
            )
            .frame(width: glowSize, height: glowSize)
            .blur(radius: 25)
        }
        .animation(.easeOut(duration: 0.12), value: intensity)
    }
}

// MARK: - Scroll wave (horizontal lines in teal/coral)

private struct ScrollWaveLayer: View {
    let intensity: CGFloat
    let phase: Double
    let windowSize: CGSize

    var body: some View {
        Canvas { context, size in
            let lineCount = 10
            let spacing = size.height / CGFloat(lineCount + 1)

            for i in 1...lineCount {
                let y = spacing * CGFloat(i)
                let waveOffset = sin(phase * 4 + Double(i) * 0.6) * 15 * intensity
                let lineOpacity = 0.08 + intensity * 0.25

                var path = Path()
                path.move(to: CGPoint(x: 0, y: y + waveOffset))

                for x in stride(from: 0, to: size.width, by: 3) {
                    let localWave = sin(phase * 3 + Double(x) * 0.025 + Double(i) * 0.8) * 4 * intensity
                    path.addLine(to: CGPoint(x: x, y: y + waveOffset + localWave))
                }

                // Alternate colors: teal and coral
                let color = i % 2 == 0 ? TEColors.teal : TEColors.coral
                context.stroke(
                    path,
                    with: .color(color.opacity(lineOpacity)),
                    lineWidth: 1 + intensity * 1.5
                )
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Resize pulse (orange border glow)

private struct ResizePulseLayer: View {
    let pulse: CGFloat

    var body: some View {
        RoundedRectangle(cornerRadius: 0)
            .strokeBorder(
                LinearGradient(
                    colors: [
                        TEColors.orange.opacity(0.7 * pulse),
                        TEColors.yellow.opacity(0.5 * pulse),
                        TEColors.orange.opacity(0.7 * pulse)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 2 + pulse * 6
            )
            .blur(radius: 6 + pulse * 14)
            .animation(.easeOut(duration: 0.18), value: pulse)
    }
}

// MARK: - Geometric accent shapes (TE style: clean circles, rounded rects)

private struct GeometricAccents: View {
    let phase: Double
    let energy: CGFloat
    let windowSize: CGSize

    var body: some View {
        let minDim = min(windowSize.width, windowSize.height)

        ZStack {
            // Large soft orange circle (drifts slowly)
            Circle()
                .fill(TEColors.orange.opacity(0.08 + energy * 0.06))
                .frame(width: minDim * 0.5, height: minDim * 0.5)
                .blur(radius: 50)
                .offset(
                    x: windowSize.width * 0.2 * sin(phase * 0.3),
                    y: windowSize.height * 0.15 * cos(phase * 0.25)
                )

            // Medium yellow circle
            Circle()
                .fill(TEColors.yellow.opacity(0.06 + energy * 0.05))
                .frame(width: minDim * 0.35, height: minDim * 0.35)
                .blur(radius: 40)
                .offset(
                    x: -windowSize.width * 0.25 * cos(phase * 0.35),
                    y: windowSize.height * 0.2 * sin(phase * 0.28)
                )

            // Small coral accent
            Circle()
                .fill(TEColors.coral.opacity(0.05 + energy * 0.04))
                .frame(width: minDim * 0.2, height: minDim * 0.2)
                .blur(radius: 30)
                .offset(
                    x: windowSize.width * 0.15 * cos(phase * 0.4),
                    y: -windowSize.height * 0.18 * sin(phase * 0.32)
                )

            // Teal accent (smaller, moves faster)
            Circle()
                .fill(TEColors.teal.opacity(0.04 + energy * 0.03))
                .frame(width: minDim * 0.15, height: minDim * 0.15)
                .blur(radius: 25)
                .offset(
                    x: -windowSize.width * 0.1 * sin(phase * 0.5),
                    y: windowSize.height * 0.12 * cos(phase * 0.45)
                )
        }
        .animation(.easeInOut(duration: 0.4), value: energy)
    }
}

// MARK: - Corner markers (TE industrial detail)

private struct CornerMarkers: View {
    let pulse: CGFloat

    var body: some View {
        GeometryReader { geo in
            let size: CGFloat = 12
            let offset: CGFloat = 16
            let color = TEColors.orange.opacity(0.3 + pulse * 0.4)

            // Top-left
            Path { p in
                p.move(to: CGPoint(x: offset, y: offset + size))
                p.addLine(to: CGPoint(x: offset, y: offset))
                p.addLine(to: CGPoint(x: offset + size, y: offset))
            }
            .stroke(color, lineWidth: 1.5)

            // Top-right
            Path { p in
                p.move(to: CGPoint(x: geo.size.width - offset - size, y: offset))
                p.addLine(to: CGPoint(x: geo.size.width - offset, y: offset))
                p.addLine(to: CGPoint(x: geo.size.width - offset, y: offset + size))
            }
            .stroke(color, lineWidth: 1.5)

            // Bottom-left
            Path { p in
                p.move(to: CGPoint(x: offset, y: geo.size.height - offset - size))
                p.addLine(to: CGPoint(x: offset, y: geo.size.height - offset))
                p.addLine(to: CGPoint(x: offset + size, y: geo.size.height - offset))
            }
            .stroke(color, lineWidth: 1.5)

            // Bottom-right
            Path { p in
                p.move(to: CGPoint(x: geo.size.width - offset - size, y: geo.size.height - offset))
                p.addLine(to: CGPoint(x: geo.size.width - offset, y: geo.size.height - offset))
                p.addLine(to: CGPoint(x: geo.size.width - offset, y: geo.size.height - offset - size))
            }
            .stroke(color, lineWidth: 1.5)
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Main view

struct SoundVisualView: View {
    let windowSize: CGSize
    let tempoBPM: Double
    let soundEnergy: CGFloat
    let keyPressCount: Int
    let resizePulse: CGFloat
    let scrollIntensity: CGFloat
    let mouseGlow: CGFloat

    var body: some View {
        TimelineView(.animation(minimumInterval: 1/60)) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            let speed = 0.08 * (60 / max(40, tempoBPM))
            let phase = t * speed

            ZStack {
                // 1) Base: frosted glass (macOS native vibrancy)
                FrostedBackground()
                    .ignoresSafeArea()

                // 2) Subtle warm tint (TE off-white feel)
                TEColors.offWhite
                    .opacity(0.15)
                    .ignoresSafeArea()

                // 3) Dot grid (TE industrial aesthetic)
                DotGrid(opacity: 0.06 + soundEnergy * 0.04)
                    .ignoresSafeArea()

                // 4) Geometric color accents (drifting circles)
                GeometricAccents(
                    phase: phase,
                    energy: soundEnergy,
                    windowSize: windowSize
                )

                // 5) Scroll wave overlay (teal/coral horizontal lines)
                ScrollWaveLayer(
                    intensity: scrollIntensity,
                    phase: phase,
                    windowSize: windowSize
                )
                .ignoresSafeArea()

                // 6) Mouse glow (warm orange/yellow)
                MouseGlowLayer(
                    intensity: mouseGlow,
                    windowSize: windowSize
                )

                // 7) Key press ripples (colorful expanding rings)
                RippleLayer(
                    keyPressCount: keyPressCount,
                    windowSize: windowSize
                )

                // 8) Resize pulse (orange border glow)
                ResizePulseLayer(pulse: resizePulse)
                    .ignoresSafeArea()

                // 9) Corner markers (TE detail)
                CornerMarkers(pulse: resizePulse)
                    .ignoresSafeArea()

                // 10) Top veil for depth
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.02),
                        Color.clear,
                        TEColors.charcoal.opacity(0.01)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
            }
        }
    }
}
