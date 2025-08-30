Here’s a practical, “how-it-really-works” mental model of window management in **Omarchy** (DHH’s opinionated Arch + Hyprland setup) and in **Hyprland** itself—what logic decides where a window goes, how focus moves, how layouts tile, and how rules override the defaults.

# 1) The objects Hyprland manages

- **Monitors** → **Workspaces** → **Windows** (aka clients). Hyprland arranges monitors on a virtual canvas (you set pixel positions), each monitor shows one workspace at a time, and each workspace holds windows managed by a layout engine. ([Hyprland Wiki][1])
- **Layers** are _not_ windows (think bars, wallpapers, notifications using `wlr-layer-shell`). They’re controlled with **layer rules** (e.g., blur a bar) and don’t participate in tiling/focus like normal windows. ([Hyprland Wiki][2])

# 2) What happens when a window spawns

Hyprland picks a **monitor/workspace**, puts the window into a **state** (tiled vs floating), and then the **layout** places it:

1. **Monitor / workspace choice**

   - By default a new window appears on the active workspace/monitor; you can hard-override with `windowrule = monitor …` and/or `windowrule = workspace …`. ([Hyprland Wiki][3])

2. **State** (tiled, floating, pseudo-tiled, fullscreen, maximized, pinned, grouped)

   - Defaults come from the current layout & config; per-app overrides are done with window rules: `float`, `tile`, `pseudo`, `fullscreen`, `maximize`, `pin`, `group` etc. ([Hyprland Wiki][3])

3. **Placement inside the layout**

   - The current **layout engine** (Dwindle or Master) decides where the new client lands (details below). Workspace-specific behavior (gaps, borders, some per-layout options) can be set via **workspace rules**. ([Hyprland Wiki][4])

# 3) Focus logic (keyboard focus vs cursor focus)

Hyprland separates **keyboard focus** from **cursor (mouse) focus**, controlled by `follow_mouse` and related variables:

- `follow_mouse = 0/1/2/3` governs how cursor movement changes focus, with extra tuning via `follow_mouse_threshold`, `mouse_refocus`, `focus_on_close`, and `float_switch_override_focus`. In short: you can keep focus keyboard-driven, detach it from the cursor, or make it follow the cursor closely. ([Hyprland Wiki][5])
- Real-world nuance: users often trip over how floating windows and `follow_mouse` interact; some edge cases are documented in issues/discussions (useful to know when something “feels wrong” despite a correct config). ([GitHub][6])

**How you move focus intentionally**

- Directional moves & swaps (`movefocus`, `swapwindow`) use keybind _dispatchers_; groups and fullscreen add special cycling rules. ([Hyprland Wiki][7], [wiki.hyprland.org][8])

# 4) The two main layout engines

## A) Dwindle (dynamic BSP)

- Think **binary tree** per workspace. Each split is vertical or horizontal based on the parent container’s W/H ratio; **by default splits are not permanent** (the orientation adapts as sizes change). Options like `preserve_split` and `force_split` make patterns stable. **Pseudotile** keeps a window’s floating size even when tiled. ([Hyprland Wiki][9])

**Typical controls & effects**

- Orientation toggles and messages (`layoutmsg`) can flip how a subtree splits (Omarchy binds `Super+J` to flip horizontal/vertical feel). ([learn.omacom.io][10])
- Great “just-tile-it” default; less rigid than i3-style containers.

## B) Master (master+stack)

- One (or more) **master** windows, rest go to a **stack**. You can set **orientation** (left/right/top/bottom/center), **mfact** (master size ratio), and whether new windows become master or join the stack (`new_status` / `new_is_master`). It supports center-master variants and smart resizing. ([Hyprland Wiki][11])

**Notes**

- Layout **choice** is global per compositor session; you don’t arbitrarily run different layouts per workspace (you _can_ tune workspace-specific rules and per-workspace orientation/behavior). ([GitHub][12])

# 5) Grouped (tabbed) windows

- Hyprland can **tab windows into a group** (`togglegroup`). You cycle the active tab with `changegroupactive`, lock groups, and control grouping via window rules (e.g., `group barred`, `deny`). Group UI colors are configurable. This is similar to i3’s tabbed containers. ([Hyprland Wiki][13])
- Variables exist to influence how focus moves within groups while cycling. ([pkg.go.dev][14])

# 6) Special workspaces (“scratchpads”)

- Hyprland has **special workspaces** you can pop over any monitor (great for terminals, notes, music). You can have **many named** specials (limit \~97). Bind `togglespecialworkspace`, and move windows in/out on demand; there are helper tools and patterns for advanced scratchpads. ([Hyprland Wiki][15], [GitHub][16], [AUR][17])

# 7) Omarchy’s “feel” on top of Hyprland

Omarchy doesn’t invent a new WM—it **curates Hyprland** with opinionated binds, defaults, and menu/scripts:

- **Keyboard-first**: launcher on `Super+Space`, Omarchy Menu on `Super+Alt+Space`, browser on `Super+B`, terminal on `Super+Return`. Open a few and you’ll see immediate tiling. ([learn.omacom.io][10])
- **Tiling/stacking ergonomics**: `Super+J` flips stack orientation, `Super+Arrow` moves focus by direction, `Super+Shift+Arrow` swaps windows in that direction. `Super+V` toggles float; `Super+W` closes; `F11/Shift+F11` full-screen overrides. Growth/resize binds (`Super+=/-` and shift variants) nudge split sizes. All these binds live in `~/.config/hypr/bindings.conf`. ([learn.omacom.io][18])
- **Mouse with intent**: hold **Super** and drag to move/resize a window (keeps Hyprland’s tiling but lets you intervene fluidly). ([learn.omacom.io][10])

# 8) Rules that override the defaults (the real power)

Use **Window Rules** and **Workspace Rules** as your declarative “policy layer”:

- **Window Rules**: float/tile certain apps, force monitor/workspace, pin across workspaces, pseudo-tile, persist floating size, set content type (photo/video/game), and even group behavior (`group lock`, `barred`, `deny`). v2 matching allows multiple fields/regex. ([Hyprland Wiki][3], [wiki.hyprland.org][19])
- **Workspace Rules**: per-workspace gaps/borders/shadows and counters; flags like “count groups instead of windows”. Layout pages also have their own per-workspace sections. ([Hyprland Wiki][4])
- **Layers**: not tiled, but you can style/blur them with **layer rules** (e.g., Waybar). ([Hyprland Wiki][2])

# 9) Inspecting and scripting the state

- `hyprctl` is the control/inspection CLI: list clients, workspaces, monitors (`-j` for JSON), send dispatchers in scripts, and batch operations. For streaming events, use socket2. (Don’t spam single calls; batch when possible.) ([Hyprland Wiki][20])

# 10) A few ready-to-paste patterns

**Directional focus & swap (core “muscle memory”)**

```ini
# Focus and swap by direction
bind = SUPER, left,  movefocus, l
bind = SUPER, right, movefocus, r
bind = SUPER, up,    movefocus, u
bind = SUPER, down,  movefocus, d

bind = SUPER SHIFT, left,  swapwindow, l
bind = SUPER SHIFT, right, swapwindow, r
bind = SUPER SHIFT, up,    swapwindow, u
bind = SUPER SHIFT, down,  swapwindow, d
```

(Dispatchers are the official way to do this.) ([Hyprland Wiki][7])

**Flip a Dwindle split / tweak its behavior**

```ini
# Toggle orientation (feel similar to Omarchy’s “stack horizontally/vertically”)
bind = SUPER, J, layoutmsg, orientationnext

dwindle {
  preserve_split = true     # keep my manual splits stable
  force_split = 0           # follow mouse (1/2 = force left/right)
  pseudotile = true
}
```

(Dwindle options & orientation messages.) ([Hyprland Wiki][9])

**Master layout with a decisive master**

```ini
# A big master on the left, new windows go to stack
master {
  orientation = left
  mfact = exact 0.67
  new_status = slave     # (or master)
  smart_resizing = true
}
```

(Master options & semantics.) ([Hyprland Wiki][11])

**Make apps behave: rules**

```ini
# Float image tools, keep their size, center on open
windowrule = float,          ^(Pinta|Gimp)$
windowrule = persistentsize, ^(Pinta|Gimp)$
windowrule = center,         ^(Pinta|Gimp)$

# Pin music controller on all workspaces (floating only)
windowrule = pin, ^(Spotify)$

# Send Slack to workspace 3, silently
windowrule = workspace 3 silent, ^(Slack)$

# Don’t auto-tab terminals into groups
windowrule = group barred, ^(kitty)$
```

(Exact rule names & effects.) ([Hyprland Wiki][3])

**A named scratchpad (special workspace)**

```ini
bind = SUPER,   S, togglespecialworkspace, notes
bind = SUPER,   S, movetoworkspace, special:notes   # send focused window there
```

(Special workspace basics & limits.) ([Hyprland Wiki][15])

**Cursor/keyboard focus policy worth trying**

```ini
# Keep keyboard and cursor focus largely independent
follow_mouse = 2
mouse_refocus = true
focus_on_close = 0
float_switch_override_focus = 1
```

(Tune if floating windows steal focus more than you like.) ([Hyprland Wiki][5])

# 11) Omarchy-specific “how to use it” cheatsheet

- **Open apps fast**: `Super+Return` (terminal), `Super+B` (browser), `Super+F` (files), `Super+T` (activity). Watch them tile automatically. ([learn.omacom.io][10])
- **Move around**: `Super+Arrow` (focus), `Super+Shift+Arrow` (swap), `Super+1..4` jump workspaces, `Super+Shift+1..4` move window to workspace. ([learn.omacom.io][18])
- **Change stack feel**: `Super+J` flips horizontal/vertical split; `Super+V` toggles float; hold **Super** and drag/resize with mouse when you want manual control. ([learn.omacom.io][10])
- **Edit binds** at `~/.config/hypr/bindings.conf`. ([learn.omacom.io][18])

---

## TL;DR logic

1. **Spawn** → rules may pin it to a monitor/workspace or float/tile it. ([Hyprland Wiki][3])
2. **Layout** (Dwindle or Master) chooses placement: dynamic BSP vs master+stack. ([Hyprland Wiki][9])
3. **Focus** is governed by keyboard vs mouse policy (`follow_mouse` and friends) and your dispatcher binds. ([Hyprland Wiki][5])
4. **Scratchpads / groups / workspace rules** give power-user overlays, tabbing, and per-workspace aesthetics/constraints. ([Hyprland Wiki][15])

If you want, I can turn your current `hyprland.conf` into an Omarchy-style profile (same keybinds/feel) _and_ add a few window/workspace rules tailored to your daily apps.

[1]: https://wiki.hypr.land/Configuring/Monitors/?utm_source=chatgpt.com "Monitors"
[2]: https://wiki.hypr.land/Configuring/Keywords/?utm_source=chatgpt.com "Keywords"
[3]: https://wiki.hypr.land/Configuring/Window-Rules/?utm_source=chatgpt.com "Window Rules"
[4]: https://wiki.hypr.land/Configuring/Workspace-Rules/?utm_source=chatgpt.com "Workspace Rules"
[5]: https://wiki.hypr.land/Configuring/Variables/?utm_source=chatgpt.com "Variables"
[6]: https://github.com/hyprwm/Hyprland/discussions/7677?utm_source=chatgpt.com "follow_mouse · hyprwm Hyprland · Discussion #7677"
[7]: https://wiki.hypr.land/Configuring/Binds/?utm_source=chatgpt.com "Binds"
[8]: https://wiki.hyprland.org/0.46.0/Configuring/Dispatchers/?utm_source=chatgpt.com "Dispatchers"
[9]: https://wiki.hypr.land/Configuring/Dwindle-Layout/?utm_source=chatgpt.com "Dwindle Layout"
[10]: https://learn.omacom.io/2/the-omarchy-manual/51/navigation "Navigation · The Omarchy Manual · DHH"
[11]: https://wiki.hypr.land/Configuring/Master-Layout/?utm_source=chatgpt.com "Master Layout"
[12]: https://github.com/hyprwm/Hyprland/issues/622?utm_source=chatgpt.com "different layout for each monitor · Issue #622 · hyprwm/Hyprland"
[13]: https://wiki.hypr.land/0.45.0/Configuring/Dispatchers/?utm_source=chatgpt.com "Dispatchers"
[14]: https://pkg.go.dev/github.com/hyprland-community/hyprls/parser?utm_source=chatgpt.com "parser package - github.com/hyprland-community/hyprls ..."
[15]: https://wiki.hypr.land/Configuring/Dispatchers/?utm_source=chatgpt.com "Dispatchers"
[16]: https://github.com/hyprland-community/hpr-scratcher?utm_source=chatgpt.com "Scratchpad management for Hyprland [maintainer=@fdev31]"
[17]: https://aur.archlinux.org/packages/hyprland-scratchpad-git?utm_source=chatgpt.com "AUR (en) - hyprland-scratchpad-git - Arch Linux"
[18]: https://learn.omacom.io/2/the-omarchy-manual/53/hotkeys "Hotkeys · The Omarchy Manual · DHH"
[19]: https://wiki.hyprland.org/0.46.0/Configuring/Window-Rules/?utm_source=chatgpt.com "Window Rules"
[20]: https://wiki.hypr.land/Configuring/Using-hyprctl/?utm_source=chatgpt.com "Using hyprctl"
