---
'@ember-joinery/ember': minor
'@ember-joinery/primitives': minor
'@ember-joinery/test-support': minor
---

Shells get a toolbar rail for the iPhone Duo outer screen. `AppShell`, `WindowFrame` (with `@fill`), `SplitView` and `Inspector` take `@toolbar` (`auto`, `on` or `off`) and yield `Toolbar` and `hasToolbar`. On a screen with a system rail, the outermost shell that asks for a rail renders it at the physical right, also in a right-to-left page. Without a rail, each shell's layout does not change. In a server-side render, there is no rail and the items render in place. `<ShellToolbarItems>` puts a page's main actions in the rail, or in place when there is no rail. The guide's shells use it.

- `@ember-joinery/primitives/system-rail`: `systemRail()` and `isRailInset()`. The rail is the safe area at the right that Safari gives on the Duo, in portrait and in landscape.
- `@ember-joinery/primitives/dom-context`: `provided(node, key)` reads a provider's data from code. `<Provide>` renders its block without a node in a server-side render, which has no `document`.
- `@ember-joinery/test-support`: `ShellToolbarHarness`, `setupSystemRail(hooks)`, and `hasShellToolbar` and `shellToolbar` on the four shell harnesses.
- A fullscreen `AppShell` gives `<html>` its background and no overscroll bounce.
- Each `SplitView` column scroller is now in the tab order (`tabindex="0"`), so the keyboard can scroll a column that holds only text. It shows a focus ring.
