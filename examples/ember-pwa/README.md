# ember-pwa

Joinery's phone shell as an installable PWA, in a Vite (Embroider) Ember app with Tailwind CSS
v4. The guide's [PWA](https://ember-workbench.dev/joinery/guide/shells/pwa.md) page explains
each part.

- `index.html` has `viewport-fit=cover`, the manifest link, the theme colours and
  `data-jn-material="glass"`.
- `public/manifest.webmanifest` asks for the `standalone` display mode, and for the Window
  Controls Overlay on a desktop.
- `public/sw.js` is a small service worker with no library. `app/service-worker.js` registers
  it in a production build only.
- The shell is an `AppShell @fullscreen` with a `TabBar` in its footer. Each tab is a route.
- The Inbox tab has a `PullToRefresh` and a Refresh button.
- The Library tab is a `NavigationStack` on two nested routes: the list, then one album.
- The Settings tab has a "Reduce transparency" switch, because Safari has no
  `prefers-reduced-transparency` query. The browser keeps the setting in `localStorage`.
- An installed desktop app shows a `TitleBar @controls="overlay"` beside the window controls.

CI builds it and runs its smoke test, which drives the shell with the harnesses of
`@ember-joinery/test-support`.

```bash
pnpm --filter ember-pwa test
```

To install the app, make a production build and serve it. A service worker needs HTTPS or
`localhost`.

```bash
pnpm --filter ember-pwa build
pnpm --filter ember-pwa exec vite preview
```

## Limits

- The icons are SVG. iOS needs a PNG `apple-touch-icon` (180 by 180) for the home screen:
  add one for a real app.
- The service worker caches the files that the first screen loads. A chunk that the app loads
  later goes in the cache on its first use.
- Change `VERSION` in `public/sw.js` when a file in `public/` changes.
- The tests run in Chrome in a browser tab. They do not install the app, and they do not run
  on a phone. The guide page has a checklist for a test on a real phone.
