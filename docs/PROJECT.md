# macOS Native Swift App Plan: “Hyprmac” — A Hyprland-like Window Manager Overlay (using only Apple-official APIs)

Below is a concise design + task plan to build a macOS native Swift app that **approximates** Omarchy/Hyprland features while staying inside **public Apple frameworks**. Where Apple provides official APIs, I cite them; where it doesn’t (notably Mission Control **Spaces**), I call that out explicitly.

---

## Scope & guardrails (what’s possible vs not)

- **You can discover existing windows system-wide** (titles, owners, bounds, levels) via **Quartz Window Services** (`CGWindowListCopyWindowInfo`). ([Apple Developer][1])
- **You can move/resize other apps’ windows** with the **Accessibility API** by setting `kAXPositionAttribute` and `kAXSizeAttribute` on AX elements; your app must be trusted for Accessibility (`AXIsProcessTrustedWithOptions`, `kAXTrustedCheckOptionPrompt`). ([Apple Developer][2])
- **You can monitor new/closed windows** and app lifecycle using **AX observers** (`AXObserverAddNotification`, `kAXWindowCreatedNotification`) and **NSWorkspace** notifications. ([Apple Developer][3])
- **You can implement global hotkeys** reliably with **event taps** (`CGEventTapCreate`, `CGEventMask`, `CGEventType`) and route them to your layout/tiler. ([Apple Developer][4])
- **You can place always-on-top overlays/panels** (bar, scratchpad) using `NSWindow.Level` and `NSPanel` (+ HIG guidance for panels). ([Apple Developer][5])
- **You can be multi-monitor aware** using `NSScreen`/`visibleFrame` for safe placement. ([Apple Developer][6])
- **You can launch/activate apps** (`NSWorkspace.openApplication` with `OpenConfiguration`; `NSRunningApplication.activate`). ([Apple Developer][7])

> **Hard limit (Spaces):** Apple has **no public API** to enumerate, create, switch, or move windows between Mission Control **Spaces**. Apple’s docs describe user workflows for Spaces but don’t expose programmatic controls; design accordingly (keep all window logic space-agnostic and keyboard-driven). ([Suporte Apple][8])

> **Privacy limit (window titles/content):** Access to some window metadata (e.g., titles) may require **Screen Recording** consent; Apple recommends techniques that don’t rely on window names. ([Apple Developer][9])

---

## Feature mapping (Hyprland → macOS-official equivalents)

| Hypr/Omarchy idea                                     | macOS-compliant approach                                                                                                                                                                                                             |
| ----------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Tiling layouts** (Dwindle/Master)                   | Build your **own layout engine** (tree model) and apply positions via Accessibility `kAXPositionAttribute`/`kAXSizeAttribute`. ([Apple Developer][2])                                                                                |
| **Directional focus / swap**                          | Keep a **window graph** in your app; on hotkeys (via event tap), compute the next target and call **AX** to focus (`kAXFocusedWindowAttribute` on app element) or raise via `NSRunningApplication.activate`. ([Apple Developer][10]) |
| **Rules** (float on app X, send to workspace Y, etc.) | Implement a **rules engine** matching bundle IDs / titles; apply **AX** actions and **NSWindow\.Level** for floating/pinned overlays. ([Apple Developer][5])                                                                         |
| **Scratchpads / special workspaces**                  | Use **borderless `NSPanel`** or `NSWindow` at higher level (e.g., `.floating`) with `.canJoinAllSpaces` behavior avoided (since no API) — instead, **toggle visibility** on hotkey. ([Apple Developer][11])                          |
| **Multi-monitor aware tiling**                        | Partition by `NSScreen.screens` and each screen’s `visibleFrame` for safe bounds. ([Apple Developer][6])                                                                                                                             |
| **Bar / menu**                                        | Make a **menu bar extra** (`NSStatusBar` / `NSStatusItem`) for quick toggles & layout selection. ([Apple Developer][12])                                                                                                             |
| **Launchers / app activation**                        | Use `NSWorkspace.openApplication` and `NSRunningApplication.activate(options:)`. ([Apple Developer][7])                                                                                                                              |

---

## Architecture

1. **Permissions bootstrap**

   - On first run, check **AX trust** and optionally prompt: `AXIsProcessTrustedWithOptions([kAXTrustedCheckOptionPrompt: true])`. Gate all AX work until granted. ([Apple Developer][13])

2. **Window graph service**

   - Periodically enumerate windows via `CGWindowListCopyWindowInfo` to seed state, then subscribe to **AX notifications** per app for `kAXWindowCreatedNotification` et al. Maintain a per-screen BSP/stack model; write adapters that translate layout nodes → `AX` set-position/size calls. ([Apple Developer][1])

3. **Input router (hotkeys)**

   - Install a **CGEvent tap** (keyboard) to receive global shortcuts, map them to actions (move focus, swap, resize splits, toggle floating, show scratchpad). ([Apple Developer][4])

4. **Layout engines**

   - **Master/stack**: configurable `mfact`, orientation;
   - **BSP (dwindle-like)**: store a binary split tree with ratios; on add/remove, rebalance and reapply frames through AX.

5. **Rules engine**

   - Match by bundle ID (`NSRunningApplication.bundleIdentifier`) and optional `kCGWindowName` (only if Screen Recording allowed). Apply **float/tile**, desired **NSWindow\.Level** overlay (for our own panels), and preferred screen quadrant. ([Apple Developer][14])

6. **UI shell**

   - **NSStatusItem** menu for enable/disable, per-screen layout, rule toggles.
   - Optional **HUD panel** (`NSPanel`) showing current workspace model & hints. ([Apple Developer][12])

7. **App control**

   - Launch/focus helpers using `NSWorkspace.OpenConfiguration` and `NSRunningApplication.activate(options:)`. ([Apple Developer][15])

---

## Security & Privacy checklist

- Request **Accessibility** permission (AX) before manipulating other apps’ windows. ([Apple Developer][13])
- Avoid depending on **window titles** unless **Screen Recording** consent is granted (Catalina+ privacy). Prefer geometry/owner PID matching. ([Apple Developer][9])

---

## Implementation tasks (with Apple-doc anchors)

### Phase 0 — Project skeleton

- Create a sandboxed **macOS AppKit** project (Swift). Add a **menu bar extra** (status item) and a simple preferences window. ([Apple Developer][12])

### Phase 1 — Permissions & capability checks

- Implement **AX trust** gate + UI (“Enable Accessibility”). Use `AXIsProcessTrustedWithOptions` + `kAXTrustedCheckOptionPrompt`. ([Apple Developer][13])
- Add diagnostics page to verify **event tap** availability and AX reachability. ([Apple Developer][4])

### Phase 2 — Window discovery & observation

- Build a **Quartz enumerator** using `CGWindowListCopyWindowInfo` to snapshot owner PID, window ID, bounds, level, on-screen flag. ([Apple Developer][1])
- For each running app (from snapshot) create an `AXUIElement` and attach an **AX observer** (`AXObserverAddNotification`) for window create/destroy/moved/resized. ([Apple Developer][3])
- Maintain **bi-directional maps**: CGWindowID ↔︎ AXUIElement ↔︎ (bundleID, PID).

### Phase 3 — Input (global hotkeys)

- Install **keyboard event tap** (`CGEventTapCreate`) filtered to key-down events; build a hotkey registry and dispatch table (JSON/Plist configurable). ([Apple Developer][4])

### Phase 4 — Layout engines

- Implement **Master/stack**: track one (or N) masters + stack order; propagate frames to windows via AX `kAXPositionAttribute` / `kAXSizeAttribute`. ([Apple Developer][2])
- Implement **BSP** (dwindle-like): tree nodes with split axis + ratio; add/remove rebalance; snapping to `NSScreen.visibleFrame` per monitor. ([Apple Developer][16])
- Add **resizing nudges** that adjust split ratios, then reflow.

### Phase 5 — Focus & swap logic

- Track **current focused window** via system-wide AX element and `kAXFocusedWindowAttribute`. Provide **directional focus** by nearest-neighbor search in layout graph; **swap** by exchanging nodes and reapplying frames. ([Apple Developer][17])
- Implement **activate app** fallback via `NSRunningApplication.activate(options:)` when AX focus fails. ([Apple Developer][18])

### Phase 6 — Rules engine

- YAML/JSON rules matching on **bundle identifier** (+ optional window title when SR consent exists). Actions: float/tile, assign monitor quadrant, maintain size, ignore. (Use `NSWindow.Level` only for **our own** overlays/panels.) ([Apple Developer][5])

### Phase 7 — Scratchpad & overlays

- Create a **borderless NSPanel** toggled by hotkey (stays above standard windows via `NSWindow.Level`). Use it for a terminal/notes scratchpad (user chooses app; your app only toggles its visibility or places your own panel). ([Apple Developer][11])

### Phase 8 — App control helpers

- Add quick actions to **launch apps** (`NSWorkspace.openApplication`) and **switch** to a running app (`NSRunningApplication.activate`). ([Apple Developer][7])

### Phase 9 — Multi-monitor polish

- For each `NSScreen`, compute tiling margins from `visibleFrame` to avoid menu bar/dock collisions; add per-monitor gaps. ([Apple Developer][16])

### Phase 10 — Stability & consent edge cases

- Handle AX timeouts/retries; batch AX updates when reflowing many windows.
- If the user **denies Screen Recording**, degrade gracefully (don’t depend on `kCGWindowName`; prefer geometry & PID). ([Apple Developer][9])

---

## Acceptance criteria (per feature)

- **Enumerate windows** across monitors with owner PID, bounds, level (Quartz snapshot validated). ([Apple Developer][1])
- **Move/resize windows** from hotkeys with <25ms per operation (AX set attribute success for position/size). ([Apple Developer][2])
- **Directional focus** cycles deterministically using AX focused window and app activation fallback. ([Apple Developer][10])
- **Master**/**BSP** layouts reflow correctly when windows add/close; respect `NSScreen.visibleFrame`. ([Apple Developer][16])
- **Scratchpad panel** toggles above normal windows using `NSWindow.Level`. ([Apple Developer][5])
- **No Spaces coupling** (works regardless of user’s Space; never relies on private APIs). ([Suporte Apple][8])

---

## Developer cookbook (API cues)

- **Window list**: `CGWindowListCopyWindowInfo` (+ keys like `kCGWindowOwnerPID`, `kCGWindowName`, `kCGWindowNumber`). ([Apple Developer][1])
- **AX element basics**: `AXUIElementCreateApplication(pid)`, `AXUIElementSetAttributeValue(...)`, `kAXPositionAttribute`, `kAXSizeAttribute`, `kAXFocusedWindowAttribute`. ([Apple Developer][2])
- **AX observing**: `AXObserverAddNotification` with `kAXWindowCreatedNotification`, moved/resized events. ([Apple Developer][3])
- **Hotkeys**: `CGEventTapCreate` (+ `CGEventMask`/`CGEventType`) to capture global key events. ([Apple Developer][4])
- **Monitors**: `NSScreen.screens`, `visibleFrame`. ([Apple Developer][6])
- **Overlays**: `NSPanel`, `NSWindow.Level`. ([Apple Developer][11])
- **Launch/activate apps**: `NSWorkspace.openApplication(at:configuration:completionHandler:)`, `NSRunningApplication.activate(options:)`. ([Apple Developer][7])

---

## Nice-to-haves (v2)

- **Per-app profile**: remember last float/tile and frame; restore on app relaunch (listen to `NSWorkspace.didLaunchApplicationNotification`). ([Apple Developer][19])
- **HUD hints**: transient `NSPanel` under cursor showing target placement and key-chords. ([Apple Developer][11])
- **Consent-aware window metadata**: if Screen Recording is granted, enrich rules with titles (`kCGWindowName`); otherwise skip. ([Apple Developer][14])

---

### What you won’t ship (by design)

- **Spaces management** (create/move/switch programmatically): **no public API**; avoid brittle hacks. Use keyboard-driven tiling per active Space. ([Suporte Apple][8])

---

If you want, I can turn this into a GitHub-ready checklist with sub-tasks and boilerplate code stubs (AX bootstrap, event tap wrapper, layout model structs) next.

[1]: https://developer.apple.com/documentation/coregraphics/cgwindowlistcopywindowinfo%28_%3A_%3A%29?utm_source=chatgpt.com "CGWindowListCopyWindowInfo(_:_:)"
[2]: https://developer.apple.com/documentation/applicationservices/1460434-axuielementsetattributevalue?utm_source=chatgpt.com "AXUIElementSetAttributeValue(_:_:_:)"
[3]: https://developer.apple.com/documentation/applicationservices/1462089-axobserveraddnotification?utm_source=chatgpt.com "AXObserverAddNotification(_:_:_:_:)"
[4]: https://developer.apple.com/documentation/coregraphics/cgevent/tapcreate%28tap%3Aplace%3Aoptions%3Aeventsofinterest%3Acallback%3Auserinfo%3A%29?language=objc&utm_source=chatgpt.com "CGEventTapCreate | Apple Developer Documentation"
[5]: https://developer.apple.com/documentation/appkit/nswindow/level-swift.struct?utm_source=chatgpt.com "NSWindow.Level | Apple Developer Documentation"
[6]: https://developer.apple.com/documentation/AppKit/NSScreen?utm_source=chatgpt.com "NSScreen - Documentation"
[7]: https://developer.apple.com/documentation/appkit/nsworkspace/openapplication%28at%3Aconfiguration%3Acompletionhandler%3A%29?utm_source=chatgpt.com "openApplication(at:configuration:completionHandler:)"
[8]: https://support.apple.com/guide/mac-help/work-in-multiple-spaces-mh14112/mac?utm_source=chatgpt.com "Work in multiple spaces on Mac"
[9]: https://developer.apple.com/videos/play/wwdc2019/701/?utm_source=chatgpt.com "Advances in macOS Security - WWDC19 - Videos"
[10]: https://developer.apple.com/documentation/applicationservices/kaxfocusedwindowattribute?utm_source=chatgpt.com "kAXFocusedWindowAttribute | Apple Developer ..."
[11]: https://developer.apple.com/documentation/appkit/nspanel?utm_source=chatgpt.com "NSPanel | Apple Developer Documentation"
[12]: https://developer.apple.com/documentation/appkit/nsstatusbar?utm_source=chatgpt.com "NSStatusBar | Apple Developer Documentation"
[13]: https://developer.apple.com/documentation/applicationservices/1459186-axisprocesstrustedwithoptions?utm_source=chatgpt.com "AXIsProcessTrustedWithOptions(_:)"
[14]: https://developer.apple.com/documentation/coregraphics/kcgwindowname?utm_source=chatgpt.com "kCGWindowName | Apple Developer Documentation"
[15]: https://developer.apple.com/documentation/appkit/nsworkspace/openconfiguration?utm_source=chatgpt.com "NSWorkspace.OpenConfiguration"
[16]: https://developer.apple.com/documentation/AppKit/NSScreen/visibleFrame?utm_source=chatgpt.com "visibleFrame | Apple Developer Documentation"
[17]: https://developer.apple.com/documentation/applicationservices/1462095-axuielementcreatesystemwide?language=objc&utm_source=chatgpt.com "AXUIElementCreateSystemWide"
[18]: https://developer.apple.com/documentation/appkit/nsrunningapplication/activate%28options%3A%29?utm_source=chatgpt.com "activate(options:) | Apple Developer Documentation"
[19]: https://developer.apple.com/documentation/appkit/nsworkspace/didlaunchapplicationnotification?language=objc&utm_source=chatgpt.com "NSWorkspaceDidLaunchApplica..."
