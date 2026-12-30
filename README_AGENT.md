# Nottam

A menu bar app for macOS 15 and later that takes screenshots, annotates them and records the screen.
Written entirely in [Blood](https://github.com/anomalyco/blood) 
## Build and run

```bash
./bundle.sh
```

```bash
open build/Nottam.app
```

macOS asks for **Screen & System Audio Recording** at the first capture; reopen Nottam after allowing
it. Auto-scroll and keystroke display also need **Accessibility**. The microphone and camera are asked
for only when a recording uses them.

The build is signed ad hoc, so macOS forgets those permissions after every rebuild. To keep them, sign
with a certificate from `security find-identity -v -p codesigning`:

```bash
NOTTAM_SIGN_IDENTITY="Apple Development: …" ./bundle.sh
```

## Default shortcuts

All use Control-Shift, and all can be changed in Settings.

| Key | Action | Key | Action |
| --- | --- | --- | --- |
| 1 | All-In-One | 6 | Previous area |
| 2 | Record screen | 7 | Scrolling capture |
| 3 | Fullscreen | 8 | Capture text |
| 4 | Area | 9 | Self-timer |
| 5 | Window | H | History |

## Video studio

Click the zoom track to add a zoom, or press on it and drag to draw one. Drag a zoom to move it and its
ends to change its length. Z adds one at the playhead, Delete removes the chosen one, ⌘Z undoes.

## Cleaning up

Captures older than 10 days are deleted, checked at most once an hour. Change the age or turn it off in
Settings. Files saved to other folders are left alone.

## Links

`nottam://` followed by `all-in-one`, `capture-area` (optionally `?x=&y=&width=&height=`),
`capture-window`, `capture-fullscreen`, `capture-previous-area`, `scrolling-capture`, `capture-text`,
`self-timer`, `record-screen` (with an area, it starts at once), `stop-recording`, `open-annotate?filepath=`, `open-from-clipboard`, `open-studio`,
`open-history`, `open-settings`, `toggle-desktop-icons` or `restore-recently-closed`.

## Layout

- `main.blood`: the run loop
- `app/`: state, behaviour and windows
- `core/`: geometry, rendering, stitching, settings and links, with tests
- `mac/`: bindings to macOS
- `dev/`: `drive` clicks and types through the app and checks the result; `snap` saves a picture of
  each window; `sheet` renders every annotation; `icon` draws the app icon

## Checks

```bash
blood check app/ core/ mac/ dev/
```

```bash
blood test core/
```

A bare `blood check`, and `blood lint`, also report 7 errors inside Blood 0.0.27's own `objc` package.
They are not in this code, and the build is unaffected.
