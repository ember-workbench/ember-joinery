# RTL

Right-to-left support for Joinery's components.

Joinery's components support right-to-left (RTL) layouts. Text alignment, positioning and
directional styles change for languages such as Arabic, Hebrew and Persian. The keyboard and the
pointer change too. The components' own strings in these languages come from your app's translator.
See [Internationalization](/internationalization/index.md), and [I18n](/primitives/i18n.md) for its
API.

<Example @name="card-rtl" @title="A card component in RTL mode." @dir="rtl" />

## Get started

There is nothing to install. Every component works in both directions. Set the direction and the
language on `<html>`, in your app's `index.html`:

```html
<!doctype html>
<html lang="ar" dir="rtl"></html>
```

Components get their direction from the nearest `dir` in the document. Thus, a part of the page in
another direction needs only `dir` on an element around it. When your code sets the direction, use
the [Direction](/components/direction.md) component, `<DirectionProvider @direction="rtl">`. It
renders that `dir`, and adds no box to the layout.

## How it works

Upstream's CLI rewrites a component's classes when you add it to an RTL project. Joinery ported its
style sheets from upstream's, and did the same rewrite once. Thus, one sheet serves both directions:

- Physical sides are logical. For example, `pl-2` is `ps-2`, `left-0` is `start-0` and `ml-auto` is
  `ms-auto`. Thus, padding, margins, borders and positions follow the text.
- Animations slide from the logical side. In RTL, a dropdown or a sheet that opens from the start
  slides in from the right.
- Some icons point in a direction: a breadcrumb's chevron, pagination's arrows and a submenu's
  chevron. They keep upstream's `cn-rtl-flip` marker as `jn-rtl-flip`, which mirrors them in RTL.

The parts that are not CSS also follow the direction, as Radix's parts do:

- Arrow keys flip. In a horizontal menu bar, tabs, a radio group or a slider, Right moves towards
  the end. In RTL, the end is on the left.
- Drags follow it: a slider's or a resizable handle's pointer, a drawer's swipe, a carousel.
- Floating parts (popovers, menus, tooltips, select lists) take `align="start"` and `"end"` from the
  direction. They are in the top layer inside their component's root, so they inherit its `dir`.
  Thus, upstream's note about passing `dir` to portal content does not apply.

The guide's examples have an **RTL** switch above them. When upstream has a right-to-left example
for a component, the component's page shows it, in Arabic.

## Reading the direction

In code, `getDirection(element)` (from `@ember-joinery/ember`, or
`@ember-joinery/primitives/direction`) reads the direction at an element. `isRTL(element)` tells
whether that direction is right to left:

```ts
import { getDirection } from '@ember-joinery/ember'

const next = getDirection(event.currentTarget as Element) === 'rtl' ? 'ArrowLeft' : 'ArrowRight'
```

## Font recommendations

For the best RTL experience, use a font with proper support for your language.
[Noto](https://fonts.google.com/noto) is a good family for it, and pairs well with Inter and
Geist. Joinery's parts take the page's `--font-sans`, so set it to the font:

```css
@import '@fontsource-variable/noto-sans-arabic';

:root {
  --font-sans: 'Noto Sans Arabic Variable', sans-serif;
}
```

## Migrating icons of your own

An icon of your own that points in a direction must flip too. Give it the `jn-rtl-flip` class, as
Joinery does for its own icons. In a Tailwind app, you can also give it `rtl:rotate-180`:

```gts
<Icon @icon={{ArrowRight}} class="jn-rtl-flip" />
```

## Testing

Render a test's component inside `<DirectionProvider @direction="rtl">` (or an element with
`dir="rtl"`). Then check what the user gets: the logical sides flip, and the arrow keys move the
other way. The harnesses read positions and keys as the browser does. Thus, you do not have to tell
them the direction.

## Upstream

shadcn/ui's [RTL](https://ui.shadcn.com/docs/rtl) pages, from `apps/v4/content/docs/rtl/` at
shadcn-ui/ui@8ab2771.
