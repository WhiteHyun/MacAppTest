# Dia Sidebar Implementation Notes

## Goal

Recreate the open/close behavior of Dia Browser's sidebar in SwiftUI while keeping the macOS window controls visually attached to the sidebar header area.

The user called out two main issues:

1. The sidebar transition did not feel natural.
2. The native traffic-light buttons briefly appeared in the wrong place when the sidebar opened or closed.

## Initial Findings

The first implementation used a layout-driven collapse:

- The sidebar width was reduced to `0`.
- The main browser content was placed beside it in an `HStack`.
- The native traffic lights were moved by reparenting their AppKit container.

That caused two classes of problems.

### 1. Sidebar motion felt mechanical

Shrinking a sidebar inside an `HStack` forces the whole view tree to reflow. Instead of feeling like a single panel sliding away, the content card and sidebar both got recomputed as the width changed.

### 2. Traffic-light buttons were unstable

The native buttons are owned by AppKit, not SwiftUI. Treating them like normal SwiftUI content caused mismatches between:

- SwiftUI sidebar layout
- AppKit titlebar layout
- animation timing

The original logic also assumed `closeButton.superview` was only the traffic-light group. In practice that parent can be a larger titlebar container, so moving it can disturb unrelated chrome.

## Applied Approach

### A. Changed the sidebar animation model

The sidebar was changed from "resize to zero" to "slide an overlay panel".

Implementation idea:

- Keep the sidebar at a fixed width.
- Place it in a leading `ZStack` overlay.
- Animate it with `offset` and `opacity`.
- Animate the browser card with a matching leading inset.

Why this is better:

- The sidebar reads as one physical panel.
- The browser card shifts smoothly instead of being relaid out harshly.
- The motion is closer to Dia/Arc-style transitions.

### B. Reserved real header space for the traffic lights

The `Work` label originally used a hard-coded leading padding value. That was too fragile because the actual native button group width can differ from the guessed value.

Fix:

- Measure the traffic-light host width at runtime.
- Derive the sidebar header leading inset from the left inset, measured traffic-light width, and a fixed title gap.

This prevents the title from overlapping the native buttons.

### C. Stopped moving the entire AppKit titlebar container

The broken intermediate state came from moving a parent view that was larger than expected.

Fix:

- Create a dedicated host `NSView`.
- Move only the three standard window buttons into that host.
- Position and animate only that host view.

This isolates the sidebar-specific motion from the rest of the titlebar.

### D. Matched traffic-light motion to sidebar motion

To make the traffic lights feel attached to the sidebar mass:

- The host view slides horizontally by the same travel distance as the sidebar.
- The host view also fades in and out during the transition.
- The timing uses a custom AppKit easing curve instead of a linear reposition.

This does not make the buttons truly part of SwiftUI, but it is close enough visually without replacing native controls.

## Files Changed

- `MacAppTest/ContentView.swift`
- `MacAppTest/SidebarView.swift`

## Validation

The environment could not complete a full Xcode build because preview/plugin and signing behavior were restricted in the sandbox. To validate the source changes, the Swift files were type-checked with previews excluded:

```sh
swiftc -typecheck /tmp/ContentView.no_preview.swift /tmp/SidebarView.no_preview.swift MacAppTest/MacAppTestApp.swift -target arm64-apple-macos26.2 -sdk /Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.2.sdk -module-cache-path /tmp/MacAppTestSwiftModuleCache
```

That type-check passed.

## Remaining Reality Check

Native traffic-light buttons live in AppKit titlebar space. Because of that, there is a limit to how perfectly they can behave like pure SwiftUI sidebar content.

Two options exist:

1. Keep native buttons and coordinate them carefully with a dedicated host view.
2. Replace them with custom-drawn controls if perfect one-body motion is more important than native behavior.

The current implementation stays on option 1 because it preserves native macOS controls while getting much closer to the intended Dia-style feeling.
