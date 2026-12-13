# Electron and Tauri

Electron and Tauri put a web page in a native window. The page can then do what a browser tab
cannot do. It can draw in the title bar. It can show the system's blur of what is behind the window.
This guide shows what the window must do, and what Joinery does in the page.

Each sample is from the example app
[`examples/ember-electron`](https://github.com/ember-workbench/ember-joinery/tree/main/examples/ember-electron).
The app is a [Window Frame](/components/window-frame.md) with a full-height sidebar, a
[Split View](/components/split-view.md), an [Inspector](/components/inspector.md) and a
[Status Bar](/components/status-bar.md). The same page runs in a browser tab, where its tests
run.

## The shell

`WindowFrame @fill={{true}}` is the root of the app. It fills the viewport. It has no
border, no radius and no shadow: the native window has those.

```gts
<WindowFrame @fill={{true}} @fullHeightSidebar={{true}} @titleId="window-title" as |frame|>
  <frame.Sidebar class="w-52">
    <TitleBar @variant="unified-compact" @controls={{this.shell.controls}} @scrollEdge="none" />
    <nav aria-label="Folders">…</nav>
  </frame.Sidebar>
  <frame.TitleBar>
    <TitleBar @variant="unified-compact" as |bar|>
      <bar.Title id="window-title">Notes</bar.Title>
    </TitleBar>
  </frame.TitleBar>
  <frame.Body class="bg-background">…</frame.Body>
  <frame.StatusBar><StatusBar as |bar|>…</StatusBar></frame.StatusBar>
</WindowFrame>
```

## The hidden title bar and the drag region

Tell the window to hide its title bar. The page then starts at the top edge of the window,
and the [Title Bar](/components/title-bar.md) is the title bar.

A window with no title bar needs a place to drag it from. The Title Bar has
`app-region: drag` (and `-webkit-app-region: drag`). Each control in it has `no-drag`, so
a button in the bar still gets its click. Mark your own elements with `data-no-drag`.

Electron reads the CSS property. Tauri does not: it moves the window from an element with the
`data-tauri-drag-region` attribute. The Title Bar takes attributes, so add the attribute there:

```gts
<TitleBar data-tauri-drag-region as |bar|>…</TitleBar>
```

Tauri applies the attribute to that element only, not to its children. The window also needs
the `core:window:allow-start-dragging` permission.

## Room for the window controls

On macOS the window's controls (close, minimize, zoom) stay when you hide the title bar.
They are at the top left, over the page. `@controls="start"` keeps room for them at the
inline start of the bar.

The room is `--jn-window-controls-inset`. While the token is `0px`, the bar uses 78px, which
fits the controls at their default place. If you move the controls, set the token:

```css
:root {
  --jn-window-controls-inset: 88px;
}
```

With a full-height sidebar, the controls are over the sidebar. Put a small Title Bar at the
top of the sidebar, as the sample above does. This bar gives the room and the drag region.

Windows and Linux draw their controls at the other end. On Windows, Electron's
`titleBarOverlay` draws them over the page. It gives the free area as `env(titlebar-area-*)`. These
are the same values as a PWA's Window Controls Overlay (see [PWA](/shells/pwa.md)). The example
keeps the width of the controls free at the end of the title bar:

```css
[data-jn-window-frame-title-bar] {
  padding-right: calc(100vw - env(titlebar-area-x, 0px) - env(titlebar-area-width, 100vw));
}
```

To make these choices, the page must know its host. In Electron, a preload script gives the platform
to the page. One small module then makes the choice:

```js
// electron/preload.cjs
contextBridge.exposeInMainWorld('joineryHost', { platform: process.platform })
```

```js
// app/platform.js
export function shellFor(platform = hostPlatform()) {
  return {
    material: platform === 'darwin' || platform === 'win32' ? 'native' : 'glass',
    controls: platform === 'darwin' ? 'start' : 'none',
  }
}
```

## Native vibrancy

Joinery's glass is a CSS `backdrop-filter`. It blurs what the page draws behind the element.
A page cannot see what is behind its window (the desktop, an other app). So no CSS in a browser tab
can blur what is behind the window.

The system can. macOS calls it vibrancy, and Windows 11 has Mica. The window draws the
material behind the page. The page must be clear where the material shows.

Set `data-jn-material="native"` on `<html>`:

```js
document.documentElement.dataset.jnMaterial = shellFor().material
```

- The background of `<html>` and `<body>` is clear.
- A material with `data-material-blending="behind-window"` draws no fill, no blur and no edge.
  The sidebar region of the Window Frame has that mark. The App Shell's sidebar and the Split View's
  sidebar column also have it when they are materials.
- Each other material stays CSS glass. A toolbar over content blurs the content, which is in
  the page.

The Window Frame itself has the page's colour, also in the `native` mode. Make the frame clear. Give
the colour to the body region:

```css
html[data-jn-material='native'] [data-jn-window-frame] {
  background-color: transparent;
}
```

```gts
<frame.Body class="bg-background">…</frame.Body>
```

The text of the sidebar is then on the system's material, not on a colour from the theme.
Use the theme's main text colour there, not the muted one.

### The window's options

In Electron, the options are on the `BrowserWindow`:

```js
// electron/main.cjs
new BrowserWindow({
  backgroundColor: '#00000000',
  // macOS
  titleBarStyle: 'hiddenInset',
  trafficLightPosition: { x: 14, y: 12 },
  vibrancy: 'sidebar',
  visualEffectState: 'followWindow',
  // Windows
  // titleBarStyle: 'hidden',
  // titleBarOverlay: { color: '#00000000', height: 38 },
  // backgroundMaterial: 'mica',
})
```

The example keeps `transparent` off. Vibrancy and Mica need only a clear background colour.
Electron's documentation says that a transparent window is not resizable.

In Tauri 2, the options are in `tauri.conf.json`:

```json
{
  "app": {
    "macOSPrivateApi": true,
    "windows": [
      {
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

`windowEffects` needs a transparent window. Tauri uses the first effect in the list that the
platform has. With `macOSPrivateApi`, a macOS window can be transparent. From Tauri 2.12.1, the
option does nothing, because that API is always on.

Linux has no such material in the two hosts. The example uses CSS glass there.

## The inactive window

A native window looks different when it is not the active window. The Title Bar listens to
the `blur` and `focus` events of the window. While the window has no focus, the bar has
`data-inactive` and its text is muted. `WindowFrame @inactive={{true}}` gives each bar in the
frame the same look.

The system does the same for its material: `visualEffectState: 'followWindow'` in Electron,
and `"state": "followsWindowActiveState"` in Tauri.

## Security defaults for the Electron window

The page is web content. Keep Node.js and Electron's API away from it.

```js
webPreferences: {
  preload: path.join(__dirname, 'preload.cjs'),
  contextIsolation: true,
  nodeIntegration: false,
  sandbox: true,
}
```

- `contextIsolation` runs the preload script in its own context. The page gets only what the
  script gives it through `contextBridge`: in the example, one string.
- `sandbox` and `nodeIntegration: false` keep Node.js out of the page.
- Deny navigation to each other origin. Deny each new window:

```js
win.webContents.on('will-navigate', (event, url) => {
  if (!isAppUrl(url)) event.preventDefault()
})
win.webContents.setWindowOpenHandler(() => ({ action: 'deny' }))
```

Load the built app from a custom protocol, not from a file. An Ember app has absolute asset
paths (`/assets/…`). Its router uses the History API. A `file://` page supports neither.
The example registers `app://joinery/`. Its handler serves `dist/`, answers with `index.html`
for a route, and serves no file outside `dist/`.

A Node.js test in the example loads `main.cjs` with a stub in place of Electron. The test checks
these options.

## Each need, in Electron and in Tauri

| Need                            | Electron (`BrowserWindow`)                          | Tauri 2 (`tauri.conf.json`)                   | In the page                                       |
| ------------------------------- | --------------------------------------------------- | --------------------------------------------- | ------------------------------------------------- |
| Hide the title bar              | `titleBarStyle: 'hiddenInset'` (`'hidden'`)         | `"titleBarStyle": "Overlay"`, `"hiddenTitle"` | `TitleBar`                                        |
| Move the window                 | reads `app-region: drag`                            | `data-tauri-drag-region`, and its permission  | `TitleBar` (`@draggable`)                         |
| Place the macOS controls        | `trafficLightPosition`                              | `"trafficLightPosition"`                      | `@controls="start"`, `--jn-window-controls-inset` |
| Windows controls over the page  | `titleBarOverlay`                                   | not in the configuration                      | `env(titlebar-area-*)`, `--jn-titlebar-*`         |
| A clear window                  | `backgroundColor: '#00000000'`                      | `"transparent": true`, `"macOSPrivateApi"`    | `data-jn-material="native"`                       |
| The material on macOS           | `vibrancy: 'sidebar'`                               | `"windowEffects": { "effects": ["sidebar"] }` | `data-material-blending="behind-window"`          |
| The material on Windows 11      | `backgroundMaterial: 'mica'`                        | `"windowEffects": { "effects": ["mica"] }`    | the same                                          |
| The inactive look               | `visualEffectState: 'followWindow'`                 | `"state": "followsWindowActiveState"`         | `data-inactive` on the bars                       |
| Keep the system out of the page | `contextIsolation`, `sandbox`, no `nodeIntegration` | capabilities and permissions                  | none                                              |
| Tell the page its platform      | a preload script and `contextBridge`                | a script that looks for `__TAURI_INTERNALS__` | `app/platform.js`                                 |

## What the example does not prove

The example's tests run the page in Chrome, with a host object that says `darwin`. They check the
options of the window with a stub in place of Electron. They do not start Electron or Tauri. The
option names are from Electron 45's documentation and from the Tauri 2 configuration reference.

Run your app on each platform that you ship. The look of vibrancy and of Mica comes from the system.
Only a real window shows it.
