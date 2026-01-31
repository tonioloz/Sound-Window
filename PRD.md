PRD — Minimal Interactive Sound Window (macOS Native)

Summary

Build a native macOS application that opens a single window behaving as a reactive sound surface.
The UI must feel entirely macOS-native, restrained, and system-aligned.

The app reacts to:
	•	Keyboard input
	•	Mouse movement
	•	Scroll
	•	Window size and window state

All interactions influence sound and subtle visual texture.

⸻

Core Concept

The window itself is part of the instrument.
	•	Interacting with the window content produces sound
	•	Resizing the window changes the tempo
	•	Opening, closing, or restoring the window subtly resets or re-phases the system

There are no controls. The OS interactions are the controls.

⸻

Design Principles (Non-negotiable)
	•	Use macOS system defaults wherever possible
	•	Respect native spacing, motion, and typography
	•	No custom chrome or fake UI
	•	The app should feel like an Apple internal experiment

⸻

UI & Window Behaviour
	•	Single resizable macOS window
	•	Default system window chrome (traffic lights, title bar)
	•	No toolbars, sidebars, or panels
	•	No custom menus beyond default app menu

The window frame is an active input, not just a container.

⸻

Window → Tempo Mapping (Critical)

Window state directly influences musical tempo.

Resize
	•	Window width and/or height maps to global tempo
	•	Larger window → slower tempo
	•	Smaller window → faster tempo
	•	Tempo changes smoothly (no jumps)

Resizing should feel like stretching or compressing time.

Window Open / Restore
	•	When the window appears or is restored:
	•	Tempo gently ramps to a default value
	•	Phase resets subtly (not a hard reset)

Window Minimise / Close
	•	Audio gently decays or pauses
	•	No abrupt stops

⸻

Inputs

The app listens to:
	•	Key down events
	•	Mouse movement (position + velocity)
	•	Scroll wheel
	•	Window resize events
	•	Window visibility state

No mouse clicks required.

⸻

Sound Design

Minimal palette, max 3 sources:
	•	Short percussive element
	•	Soft sustained tone
	•	Light texture or grain

No complex synthesis, no presets.

⸻

Input → Sound Mapping

Mappings should feel continuous and forgiving.

Examples:
	•	Key pressed
	•	Triggers short sound
	•	Pitch derived from key code
	•	Mouse velocity
	•	Controls filter cutoff or amplitude
	•	Scroll
	•	Controls texture density or reverb wetness
	•	Window size
	•	Controls global tempo

Tempo is never manually set. It is always emergent from the window.

⸻

Visual System
	•	Single visual layer
	•	Abstract, minimal
	•	Reacts subtly to sound energy and tempo

Possible visuals:
	•	Soft gradient shifts
	•	Single deforming shape
	•	Noise/grain modulation

Visuals must never dominate the sound.

⸻

Motion
	•	Use native animation curves
	•	Slow, calm transitions
	•	No playful or bouncy easing

⸻

Idle Behaviour

When there is no interaction:
	•	Tempo stabilises
	•	Sound slowly decays or drones quietly
	•	Visual motion slows but never freezes

⸻

Platform & Stack
	•	macOS only
	•	SwiftUI
	•	CoreAudio or AudioKit
	•	Native event handling

⸻

Constraints
	•	One day build
	•	One window
	•	One visual system
	•	One sound engine

Any new idea must replace an existing one.

⸻

Success Criteria
	•	Resizing the window feels musical
	•	The window itself feels alive
	•	The app feels native without explanation
	•	The experience is calming, tactile, and expressive

⸻
