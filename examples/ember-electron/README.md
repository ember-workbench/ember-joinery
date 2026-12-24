# ember-electron

Joinery's desktop shell in an Electron window, in a Vite (Embroider) Ember app with Tailwind
CSS v4. The guide's
[Electron and Tauri](https://ember-workbench.dev/joinery/guide/shells/electron-and-tauri.md)
page explains each part.

The shell is a `WindowFrame @fill` with a full-height sidebar, a `TitleBar`, a `SplitView`, an
`Inspector` and a `StatusBar`. `app/platform.js` decides two things from the host:

| Host                | `data-jn-material` | Sidebar `TitleBar @controls` |
| ------------------- | ------------------ | ---------------------------- |
| A browser tab       | `glass`            | `none`                       |
| Electron on macOS   | `native`           | `start`                      |
| Electron on Windows | `native`           | `none`                       |
| Electron on Linux   | `glass`            | `none`                       |

With `native`, the page is clear below the sidebar, and the window draws the material there:
vibrancy on macOS, Mica on Windows.

## In a browser

```bash
pnpm --filter ember-electron start
pnpm --filter ember-electron test
```

The test command first runs a Node.js test of `electron/main.cjs` with a stub in place of
Electron. It then builds the app and runs the smoke test in Chrome. CI runs both.

## In Electron

Electron is not a dependency of this package: its binary is large, and each install and each
CI run would download it. The scripts get a pinned version with `pnpm dlx`. The first run
downloads the binary.

```bash
pnpm --filter ember-electron electron       # builds the app, then opens dist/ in a window
pnpm --filter ember-electron start          # in one terminal: the Vite dev server
pnpm --filter ember-electron electron:dev   # in a second terminal: a window on that server
```

`electron:dev` loads `http://localhost:5173`. If Vite prints a different port, change the
script.

`electron/main.cjs` makes the window:

- `titleBarStyle: 'hiddenInset'` and `trafficLightPosition` on macOS: no title bar, and the
  window controls stay.
- `vibrancy: 'sidebar'` and `visualEffectState: 'followWindow'` on macOS.
- `titleBarStyle: 'hidden'`, `titleBarOverlay` and `backgroundMaterial: 'mica'` on Windows.
- `backgroundColor: '#00000000'`, so the window's material shows where the page is clear.
  `transparent` stays `false`: vibrancy and Mica do not need it, and Electron's documentation
  says that a transparent window is not resizable.
- `contextIsolation: true`, `nodeIntegration: false` and `sandbox: true`. The preload script
  gives the page one value, `joineryHost.platform`.
- It denies navigation to each other origin, and it denies each new window.

### Why a custom protocol

The window loads `app://joinery/`, not a file. The built app has absolute asset paths
(`/assets/…`), and its router uses the History API. A `file://` page resolves `/assets` from
the root of the disk, and it cannot change its path. The `app` protocol serves `dist/` from
the root, and it answers with `index.html` for a route. It serves no file outside `dist/`.

## In Tauri 2

The page needs no change for Tauri, but for the two points below. This configuration does in
`src-tauri/tauri.conf.json` what `electron/main.cjs` does:

```json
{
  "build": { "frontendDist": "../dist", "devUrl": "http://localhost:5173" },
  "app": {
    "macOSPrivateApi": true,
    "windows": [
      {
        "title": "Notes",
        "width": 1200,
        "height": 800,
        "transparent": true,
        "titleBarStyle": "Overlay",
        "hiddenTitle": true,
        "trafficLightPosition": { "x": 14, "y": 18 },
        "windowEffects": {
          "effects": ["sidebar", "mica"],
          "state": "followsWindowActiveState"
        }
      }
    ]
  }
}
```

- `windowEffects` needs `transparent: true`. Tauri uses the first effect in the list that the
  platform has: `sidebar` on macOS, `mica` on Windows 11.
- `macOSPrivateApi` lets a macOS window be transparent. From Tauri 2.12.1 the option does
  nothing, because the API is always on.
- `titleBarStyle` and `trafficLightPosition` are for macOS.

The two changes in the page:

1. Tauri has no preload script. Set `window.joineryHost = { platform }` before the app starts,
   for example in a script in `index.html` that looks for `window.__TAURI_INTERNALS__`.
2. Tauri moves the window from an element with the `data-tauri-drag-region` attribute, not from
   the CSS `app-region` property. Add the attribute to each `TitleBar`, and give the window the
   `core:window:allow-start-dragging` permission.

## What is not run

- The tests do not start Electron. The Node.js test checks the options that `main.cjs` gives
  to Electron, and the smoke test runs the page in Chrome with a `darwin` host object.
- Nobody ran the Electron scripts, on macOS or on Windows, when this example was written. The
  option names are from Electron 45's documentation.
- Nobody ran the Tauri configuration. Its option names are from the Tauri 2 configuration
  reference.
