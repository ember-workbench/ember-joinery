# iOS stack

A phone app with a navigation stack: a list with a large title, and two levels below it.

<Example @name="ios-stack" @title="ios-stack" @block={{true}} @blockHeight={{760}} />

The shell is an [App Shell](/components/app-shell.md) in its fullscreen mode, with a
[Navigation Stack](/components/navigation-stack.md) in its content. Each screen has the same
[Navigation Bar](/components/navigation-bar.md). The first screen has a large title, which goes into
the bar as the list scrolls. A row is an [Item](/components/item.md) that pushes the screen of a
trail. A row of that screen pushes the screen of a waypoint. The bar then has a back button, an
inline title and the actions of the screen.

Pick 375 to see the shell on a phone. Press Glass to see the shell as glass.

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

| File                            | What it is                                                         |
| ------------------------------- | ------------------------------------------------------------------ |
| `ios-stack.gts`                 | The page: the shell, the stack, the bar, and the screen that shows |
| `ios-stack/trail-list.gts`      | The first screen: a row for each trail                             |
| `ios-stack/trail-detail.gts`    | The second screen: one trail and its waypoints                     |
| `ios-stack/waypoint-detail.gts` | The third screen: one waypoint                                     |
| `ios-stack/data.ts`             | The sample data: the trails and their waypoints                    |

The page keeps the trail and the waypoint that show in two tracked properties. The depth of
the stack comes from them (`@depth`), and `@onBack` clears the deeper one. The stack has
`@edgeSwipe={{false}}`. Without it, a swipe from the edge goes back in an installed app (see
[Navigation Stack](/components/navigation-stack.md)).

The bar is in the content, not in the shell's header. It sticks to the top of what scrolls. Its
large title needs the scroll position of the content.

## Phone mode

The shell is the phone mode: it has one layout, the layout of a phone. On a window wider than 30rem,
the same layout is a centred column 30rem wide. The column has a border at each side.

A row is 44px high or more, and each button of the bar is 44px. Back returns to the screen before.
On the first level, the back button names that screen (`Trails`). On the second level, it says
`Back`, because a trail name can be too long for the bar.

## Glass

The shell does not set `data-jn-material`. Set `data-jn-material="glass"` on the root of your app
(see [Materials](/getting-started/materials.md)). The bar is a material. The shell is fullscreen, so
the content scrolls under the bar.

On the first screen the bar is clear while the large title shows, where the browser has
scroll-driven animations. The bar has a soft scroll edge. The rows are content: they stay opaque.

## With the router

In an app with a router, the nested routes are the stack. Remove the tracked properties. Give the
stack `@root` in place of `@depth` and `@onBack`. Render each screen in a leaf route:

```ts
// app/router.ts
Router.map(function () {
  this.route('trails', function () {
    this.route('trail', { path: '/:trail_id' }, function () {
      this.route('waypoint', { path: '/:waypoint_id' })
    })
  })
})
```

```gts
// app/templates/trails.gts
<NavigationStack @root="trails" as |stack|>
  <NavigationBar as |bar|>
    <bar.Leading><stack.BackButton class="h-11" /></bar.Leading>
    <bar.Title>{{this.title}}</bar.Title>
  </NavigationBar>
  {{outlet}}
</NavigationStack>
```

A row is then a `LinkTo` with the `asItem` modifier (see [Item](/components/item.md)), and it
needs no `click` listener:

```gts
<LinkTo @route="trails.trail" @model={{trail.id}} {{asItem}}>
  <ItemContent>
    <ItemTitle>{{trail.name}}</ItemTitle>
  </ItemContent>
</LinkTo>
```

## Accessibility

- The shell has one `<main>` and one `<h1>`: the `Title` of the navigation bar. The large title
  is a visual copy, with `aria-hidden`.
- The first element is the link `Skip to main content`.
- The `<main>` scrolls, so it is in the tab order and the arrow keys scroll it.
- After a push or a pop, the content starts at its top and focus goes to the `<main>`. The
  control that had focus is not there after the change.
- The buttons of the bar that have only an icon have names: `Add a trail`, `Share trail`,
  `Save trail`. `Save trail` is a toggle with `aria-pressed`.
- The chevron of a row and the chevron of the back button use `jn-rtl-flip`. Where the text runs
  right to left, they point the other way.

## Testing

The test of the shell uses `AppShellHarness` as a page object. The children of the page object are
`NavigationStackHarness` and `NavigationBarHarness`. The test also uses `ItemHarness` for the rows
and `ButtonHarness` for the actions of the bar. See the Test tab.
