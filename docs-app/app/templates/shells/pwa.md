# PWA

An installed web app has no browser around it. It has no address bar and no back button. On a phone,
it has no margin round the screen. The shell must do the work of the browser. This guide shows what
an installed app needs from a shell, and how Joinery gives it.

Each sample is from the example app
[`examples/ember-pwa`](https://github.com/ember-workbench/ember-joinery/tree/main/examples/ember-pwa). The
app is a phone shell with three tabs, a stack and a settings screen.

## The viewport and the safe areas

A phone keeps parts of the screen for itself: the notch, the rounded corners and the home
indicator. By default the browser keeps the page out of them. An app must draw below them. Ask for
the full screen:

```html
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover" />
```

The page then gets the size of each kept part as `env(safe-area-inset-*)`. Joinery reads them
into four tokens, which are 0 in a browser tab:

| Token              | What it is                                 |
| ------------------ | ------------------------------------------ |
| `--jn-safe-top`    | The status bar and the notch               |
| `--jn-safe-bottom` | The home indicator                         |
| `--jn-safe-left`   | The notch, when the phone is on its side   |
| `--jn-safe-right`  | The same, for the other side of the screen |

Each bar of a shell pads itself with these tokens: [App Shell](/components/app-shell.md),
[Navigation Bar](/components/navigation-bar.md), [Tab Bar](/components/tab-bar.md) and
[Title Bar](/components/title-bar.md). Use the tokens for your own fixed elements:

```css
.compose-button {
  position: fixed;
  inset-block-end: calc(var(--jn-safe-bottom) + 1rem);
  inset-inline-end: calc(var(--jn-safe-right) + 1rem);
}
```

## The manifest

The manifest tells the browser that the page is an app, and how to show it.

```html
<link rel="manifest" href="/manifest.webmanifest" />
<meta name="theme-color" content="#ffffff" media="(prefers-color-scheme: light)" />
<meta name="theme-color" content="#0a0a0a" media="(prefers-color-scheme: dark)" />
<meta name="mobile-web-app-capable" content="yes" />
<meta name="apple-mobile-web-app-capable" content="yes" />
```

```json
{
  "name": "Joinery PWA",
  "short_name": "Joinery",
  "id": "/",
  "start_url": "/",
  "scope": "/",
  "display": "standalone",
  "display_override": ["window-controls-overlay", "standalone"],
  "theme_color": "#ffffff",
  "background_color": "#ffffff",
  "icons": [
    { "src": "/icon.svg", "sizes": "any", "type": "image/svg+xml", "purpose": "any" },
    { "src": "/icon-maskable.svg", "sizes": "any", "type": "image/svg+xml", "purpose": "maskable" }
  ]
}
```

- `display: "standalone"` removes the browser's bars. `display_override` asks first for the
  Window Controls Overlay, which only a desktop has (see below).
- Give the theme colours the value of the theme's `--background`. The status bar and the app's top
  bar then have one colour.
- A maskable icon fills its square, and its mark stays in the middle 80%.
- iOS does not use an SVG icon for the home screen. Add a PNG `apple-touch-icon` of 180 by 180
  pixels for a real app. The example has none.

## Standalone display mode

CSS can tell an installed app from a browser tab:

```css
@media (display-mode: standalone) {
  .install-hint {
    display: none;
  }
}
```

Joinery's components use the same test where a tab and an app must behave differently. The
edge swipe of the Navigation Stack is the main case (see below).

## The service worker

With a service worker, the app can start with no network. The example has a small one with no
library, in `public/sw.js`:

- On install, it puts the page and the files of `public/` in a cache. The cache has a version
  in its name.
- A navigation goes to the network first. With no network, the cached page answers, and the
  router shows the route.
- A static file comes from the cache first. The build puts a hash in each file name, so a
  cached file is never old.
- A new version waits. It starts only after a message from the page. Thus an open app does not
  change version while the user works.

```js
self.addEventListener('message', event => {
  if (event.data?.type === 'SKIP_WAITING') self.skipWaiting()
})

self.addEventListener('fetch', event => {
  const { request } = event
  if (request.method !== 'GET' || new URL(request.url).origin !== self.location.origin) return
  event.respondWith(request.mode === 'navigate' ? networkFirst(request) : cacheFirst(request))
})
```

Register the worker in a production build only. In development and in tests it serves old
files from its cache.

```js
// app/app.js
if (config.environment === 'production') registerServiceWorker()
```

The example's Settings screen shows an Update button while a new version waits. The button
sends the message. The page loads again when the new version has control.

## The shell

`AppShell @fullscreen={{true}}` makes the shell the size of the window. Only the content
scrolls. It scrolls below the bars, so a glass bar has content to blur. The page itself
does not scroll or bounce.

```gts
<AppShell @fullscreen={{true}} as |shell|>
  <shell.Main>{{outlet}}</shell.Main>
  <shell.Footer @material={{false}} @scrollEdge="none">
    <TabBar as |bar|>
      <LinkTo @route="inbox" {{bar.item}}><Icon @icon={{Inbox}} /><span>Inbox</span></LinkTo>
      <LinkTo @route="library" {{bar.item}}><Icon @icon={{Images}} /><span>Library</span></LinkTo>
      <LinkTo @route="settings" {{bar.item}}><Icon @icon={{Settings}} /><span>Settings</span></LinkTo>
    </TabBar>
  </shell.Footer>
</AppShell>
```

```css
[data-jn-app-shell] {
  --app-shell-footer-height: 3.0625rem;
}
```

The [Tab Bar](/components/tab-bar.md) is the material, so the footer is not. Each tab is a
route. The `item` modifier makes a `LinkTo` an item. The router's `active` class shows the
current tab, also when a route below the tab's route is active.

## Stack navigation with the router

An installed app has no browser back button, so each screen below the first needs its own.
The [Navigation Stack](/components/navigation-stack.md) reads the depth from the router: the
nested routes are the stack.

```js
// app/router.js
Router.map(function () {
  this.route('inbox', { path: '/' })
  this.route('library', function () {
    this.route('album', { path: '/:album_id' })
  })
  this.route('settings')
})
```

```gts
// app/templates/library.gjs
<NavigationStack @root="library" as |stack|>
  <NavigationBar @largeTitle={{not stack.canGoBack}} as |bar|>
    <bar.Leading><stack.BackButton /></bar.Leading>
    <bar.Title>{{this.title}}</bar.Title>
  </NavigationBar>
  {{outlet}}
</NavigationStack>
```

A `LinkTo` to `library.album` pushes a screen. The back button goes to the parent route, not
to the last entry of the history. Thus a user who opens the app on `/library/forest` from a
link can still go back to the list.

### The edge swipe

`@edgeSwipe` sets when a swipe from the inline-start edge goes back.

| Value   | When the swipe goes back                                          |
| ------- | ----------------------------------------------------------------- |
| `auto`  | Only in an installed app: `display-mode: standalone`, the default |
| `true`  | Always                                                            |
| `false` | Never                                                             |

`auto` is off in a browser tab, because the browser has its own back gesture on the same edge.
Two gestures on one edge would each go back, to different places.

A known risk stays. On iOS, an installed app also has a system gesture on that edge. This gesture
goes back in the history. When the history and the stack agree, the two gestures have the same
result. When they do not agree, the results are different. They do not agree, for example, after the
user opens the app on a deep link.

Test the swipe on an iPhone. If the two gestures conflict in your app, set `@edgeSwipe={{false}}`.

## Pull to refresh

The browser has its own pull to refresh in a tab. An installed app on Android keeps it.
[Pull to Refresh](/components/pull-to-refresh.md) sets `overscroll-behavior-y: contain` on its
scroll container, so only one of the two runs. A fullscreen App Shell also sets
`overscroll-behavior: none` on itself, so the page does not bounce behind the bars.

In a fullscreen shell, the shell's content is the element that scrolls. Give that element to Pull to
Refresh, so the list still scrolls below the tab bar:

```gts
<PullToRefresh @onRefresh={{this.reload}} @scrollElement={{this.scrollElement}} as |pull|>
  <NavigationBar @largeTitle={{true}} as |bar|>
    <bar.Title>Inbox</bar.Title>
    <bar.Trailing>
      <Button @variant="ghost" @size="sm" disabled={{pull.isRefreshing}} {{on "click" pull.refresh}}>
        Refresh
      </Button>
    </bar.Trailing>
  </NavigationBar>
  …
</PullToRefresh>
```

```js
scrollElement = document.querySelector('[data-jn-app-shell-main]')
```

Always give a Refresh button. The gesture needs a touch or a pen. A keyboard, a mouse and a
screen reader cannot use it.

## Glass and "Reduce transparency"

The bars are [materials](/getting-started/materials.md). Set `data-jn-material="glass"` on
`<html>` to make them glass:

```html
<html lang="en" data-jn-material="glass"></html>
```

A material is opaque again for a user who asks the system for less transparency. Chrome and
Firefox tell the page with the `prefers-reduced-transparency` query. Safari has no such query.
Safari is the browser of each installed app on iOS. Give the user a setting in the app:

```gts
<Label for="reduce-transparency">Reduce transparency</Label>
<Switch
  id="reduce-transparency"
  @checked={{this.appearance.reduceTransparency}}
  @onCheckedChange={{fn this.set "reduceTransparency"}}
/>
```

```js
// app/appearance.js
if (appearance.reduceTransparency) root.dataset.jnTransparency = 'reduced'
else delete root.dataset.jnTransparency
localStorage.setItem(KEY, JSON.stringify(appearance))
```

With `data-jn-transparency="reduced"` on the root, each material is opaque. The example keeps
the setting in `localStorage`, and applies it before the app renders.

## Window Controls Overlay on a desktop

An installed app on a desktop has a title bar from the system. With
`"display_override": ["window-controls-overlay"]`, the user can give that area to the page.
Only the window's controls stay, and the page draws beside them.

The browser gives the place and the size of the free area as `env(titlebar-area-*)`. Joinery
reads them into tokens:

| Token                  | What it is                      | In a browser tab |
| ---------------------- | ------------------------------- | ---------------- |
| `--jn-titlebar-x`      | Where the free area starts      | `0px`            |
| `--jn-titlebar-y`      | Its distance from the top       | `0px`            |
| `--jn-titlebar-width`  | Its width, without the controls | `100%`           |
| `--jn-titlebar-height` | Its height                      | `0px`            |

`TitleBar @controls="overlay"` takes its place and its size from these tokens. It is also a drag
region: the user moves the window with it. Render it only while the overlay shows:

```gts
{{#if this.hasOverlay}}
  <shell.Header @as="div" @material={{false}} @scrollEdge="none">
    <TitleBar @controls="overlay" @variant="unified-compact" @scrollEdge="none" as |bar|>
      <bar.Title @as="div">Joinery</bar.Title>
    </TitleBar>
  </shell.Header>
{{/if}}
```

```js
overlay = navigator.windowControlsOverlay
@tracked hasOverlay = this.overlay?.visible ?? false
// The user can turn the overlay on and off: listen to `geometrychange`.
```

```css
[data-jn-app-shell] {
  --app-shell-header-height: env(titlebar-area-height, 2.375rem);
}
```

A [Navigation Bar](/components/navigation-bar.md) in the content stops below the shell's header
with no more CSS. The content has the header's height as its scroll padding. A sticky bar
stops there.

The header region is a `<div>` here, because the Title Bar is a `<header>` itself. Only
Chromium on a desktop has the overlay. For a window with no browser at all, see
[Electron and Tauri](/shells/electron-and-tauri.md).

## Test on a real phone

A desktop browser does not show the safe areas, the system gestures or the installed mode.
Install the app on an iPhone and on an Android phone. Then check each point:

- The app opens with no browser bars, and the status bar has the theme's colour.
- No bar is below the notch or the home indicator, upright and on its side.
- The content scrolls below the tab bar, and the last row can scroll clear of it.
- Each tab opens its screen, and the current tab shows as current.
- The back button goes up one screen. A swipe from the edge does the same, and does it one time.
- A pull at the top of the list refreshes one time, and the page does not load again.
- The Refresh button does what the pull does.
- With "Reduce transparency" on, each bar is opaque. The setting is still on after the app
  starts again.
- With the system's larger text, no label in a bar is cut off.
- In flight mode, the app starts and shows its last screens.
- After a new deploy, the app shows the Update button, and the button loads the new version.
- VoiceOver and TalkBack read each tab, the back button and the "Refreshing" status.
