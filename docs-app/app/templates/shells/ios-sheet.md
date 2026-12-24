# iOS sheet

A phone map screen with sheets: a sheet with two detents, and a cover of the full screen.

<Example @name="ios-sheet" @title="ios-sheet" @block={{true}} @blockHeight={{760}} />

The shell is an [App Shell](/components/app-shell.md) in its fullscreen mode. It has a
[Navigation Bar](/components/navigation-bar.md) and a drawing in place of a map. The button
`Show places` opens a [Drawer](/components/drawer.md) from the bottom with two snap points. The snap
points are a medium detent at about half of the screen, and a large detent. The drawer is not modal,
so the map behind it stays in use.

The button in the bar opens a [Sheet](/components/sheet.md) as high as the screen: a cover. The rows
of the drawer are [Items](/components/item.md). Pick 375 to see the shell on a phone. Press Glass to
see the shell as glass.

## Installation

No package exports the shells. Copy the files of the shell into your app. The Template tab shows
each file. The Copy button copies all the files. The shell uses `@ember-joinery/ember`,
`@ember-joinery/primitives` and the icons of lucide:

```bash
pnpm add @ember-joinery/ember @ember-joinery/primitives lucide
```

The shell uses Tailwind utilities for its layout. See
[Installation](/getting-started/installation.md) for a Tailwind app.

The shell avoids the safe areas of the device (`--jn-safe-top` and the others). These values are 0
until the page covers the full screen. To make the page cover the full screen, add
`viewport-fit=cover` to the viewport `<meta>` of your app. That is the work of the app, not of the
shell.

## Files

| File                            | What it is                                                   |
| ------------------------------- | ------------------------------------------------------------ |
| `ios-sheet.gts`                 | The page: the shell, the bar, and the place that is selected |
| `ios-sheet/place-map.gts`       | The screen behind the sheet: the drawing and the pins        |
| `ios-sheet/places-sheet.gts`    | The button `Show places`, and the sheet with its detents     |
| `ios-sheet/add-place-cover.gts` | The button of the bar, and the cover                         |
| `ios-sheet/data.ts`             | The sample data: the places                                  |

The sheet is a `Drawer` with `@modal={{false}}` and `@snapPoints` of `0.5` and `1`. The
component keeps the snap point in `detent` (`@activeSnapPoint`). Thus a button in the sheet can
change the detent. Because the component keeps the snap point, the sheet also opens at the medium
detent each time. The content of the drawer has the classes `h-full max-h-[97%]`, as a drawer with
snap points needs.

The cover is a `Sheet` with `@side="bottom"` and the class `h-dvh`. It is over the shell, so
it avoids the safe areas itself. The sheet and the cover are in the top layer of the browser. They
have `max-w-[30rem]` to stay in the column on a wide window.

## Phone mode

The shell is the phone mode: it has one layout, the layout of a phone. On a window wider than 30rem,
the same layout is a centred column 30rem wide. The column has a border at each side.

The sheet has the full width of the screen and a handle at its top. Drag the sheet between the
detents. To close it, drag it down from the medium detent. At the medium detent the map above it
stays in use. The buttons of the sheet and the pins are 44px. The cover fills the screen, with
Cancel and Save in its own bar.

## Glass

The shell does not set `data-jn-material`. Set `data-jn-material="glass"` on the root of your app
(see [Materials](/getting-started/materials.md)). The navigation bar is a material. The map scrolls
under the bar.

The sheet is a material with the `sheet` surface. Its content has the class `jn-material` and
`data-material="sheet"`, so it blurs the map behind it. The class of a material sets a position, so
the content has the class `fixed` again. The text in the sheet uses the main text colour, not the
muted one. The cover fills the screen and has nothing behind it to show, so it stays opaque.

Some styles draw the surface of a drawer on its `::before` (Maia, Mira and Luma). In these styles,
the content of the drawer cannot be a material. Remove the two attributes there.

## With the router

This shell has one screen. The sheet and the cover are state of that screen, not routes. To
give the cover a URL, make it a nested route. Control the `Sheet` from the router:

```gts
// app/templates/nearby.gts
<Sheet @open={{this.isAdding}} @onOpenChange={{this.setAdding}} as |cover|>
  <cover.Content @side="bottom" @showCloseButton={{false}} class="h-dvh">
    {{outlet}}
  </cover.Content>
</Sheet>
```

```ts
get isAdding() {
  return this.router.currentRouteName === 'nearby.add'
}

setAdding = (open: boolean) => this.router.transitionTo(open ? 'nearby.add' : 'nearby')
```

The button of the bar is then a `LinkTo` to `nearby.add`.

## Accessibility

- The shell has one `<main>` and one `<h1>`: the `Title` of the navigation bar.
- The first element is the link `Skip to main content`.
- The map is a region with the name `Map`. Each pin is a button with the name of its place and
  `aria-pressed`. The selected place is also text, in a `role="status"` element.
- The sheet is a dialog with the name `Places nearby`. It is not modal: focus can go back to
  the page, and Escape closes it.
- A drag needs a pointer. The button `Make the sheet larger` (then `Make the sheet smaller`)
  changes the detent, and the button `Close` closes the sheet.
- The cover is a modal dialog with the name `New place`. It keeps focus inside, and Cancel,
  Save and Escape close it. Each field has a label.

## Testing

The test of the shell uses `AppShellHarness` as a page object. The children of the page object are
`NavigationBarHarness`, `DrawerHarness` and `SheetHarness`. The test also uses `ButtonHarness` for
the pins and `ItemHarness` for the rows of the sheet. See the Test tab.
