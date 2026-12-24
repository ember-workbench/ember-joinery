# Materials

A material is a surface that shows the page behind it. It is a blur of the backdrop, below a fill of
the surface's own colour. Joinery's bars and panes are materials. They are opaque until the app asks
for glass.

shadcn/ui has no materials. These are Joinery's own, and they are the same in each style.

<Example @name="materials-demo" @title="Materials" @fullWidth={{true}} />

## Turn glass on

Set `data-jn-material="glass"` on the root of the app:

```html
<html data-jn-material="glass"></html>
```

Each material below that element is then glass. The attribute works on any element, so one part
of a page can be glass and the rest opaque.

| Where                                   | What it does                                      |
| --------------------------------------- | ------------------------------------------------- |
| `data-jn-material="glass"` on a parent  | Each material inside it is glass                  |
| `data-jn-material="glass"` on one part  | That material is glass                            |
| `data-jn-material="opaque"` on one part | That material stays opaque inside a glass parent  |
| `data-jn-material="native"` on `<html>` | Glass, with the window's own vibrancy (see below) |

## Make an element a material

Add the `jn-material` class, and pick the material with `data-material`:

```html
<header class="jn-material" data-material="bar" data-scroll-edge="hard">…</header>
```

Set the material's colour with `--jn-material-color`, not with `background`. The glass rules
make the element's own background clear, and they use that variable for the fill.

### Thickness

A thicker material blurs more and shows less of the backdrop.

| `data-material` | Blur | Fill |
| --------------- | ---- | ---- |
| `ultrathin`     | 12px | 60%  |
| `thin`          | 20px | 68%  |
| `regular`       | 30px | 76%  |
| `thick`         | 40px | 86%  |

### Surfaces

A surface is a thickness and a colour for one use.

<Example @name="materials-surfaces" @title="Surfaces" @fullWidth={{true}} />

| `data-material` | Colour         | Use                                                        |
| --------------- | -------------- | ---------------------------------------------------------- |
| `bar`           | `--background` | A header, a toolbar, a tab bar                             |
| `sidebar`       | `--sidebar`    | A sidebar or an inspector                                  |
| `sheet`         | `--popover`    | A sheet or a dialog                                        |
| `popover`       | `--popover`    | A popover or a menu                                        |
| `hud`           | dark           | A panel that floats over the content, dark in both schemes |

## Scroll edges

A bar shows where content scrolls below it. `data-scroll-edge="hard"` is a line, for a desktop
window. `data-scroll-edge="soft"` fades the content out past the bar's edge, for a phone. A bar
at the bottom adds `data-scroll-edge-side="top"`. Use one edge style in a view.

The line of `hard` needs no material: an element with `data-scroll-edge="hard"` and no
`jn-material` class has the line too. The fade of `soft` uses the colour of the material, so it
shows only on a `jn-material` element.

## Rules for glass

- Glass is for the navigation layer: bars, sidebars, sheets and menus. Content stays opaque.
- Do not put a material inside a material. The inner one has nothing to blur.
- Content must scroll below a bar for the bar to show it. [App Shell](/components/app-shell.md)
  does this in its fullscreen mode, and with sticky bars when the page scrolls.

## Accessibility

Text on glass must stay readable over any backdrop.

- **Contrast floor.** No material has a fill below 60%. With the theme's text, each material
  keeps WCAG AA's 4.5:1 over a black backdrop and over a white one. This applies in light and in
  dark. A test in the repository checks each thickness and surface for that contrast. Muted text
  (`--muted-foreground`) on glass can have less contrast. On a material, use the theme's main
  text colour.
- **The user's settings.** A material is opaque when the user asks for less transparency
  (`prefers-reduced-transparency`), for more contrast (`prefers-contrast: more`), or uses forced
  colours.
- **Safari.** Safari does not have the `prefers-reduced-transparency` query. Give the user a
  setting in the app, and set `data-jn-transparency="reduced"` on the root when it is on. Each
  material is then opaque.
- **Old browsers.** A browser without `backdrop-filter` gets opaque materials.

## Native vibrancy

In a browser tab, a page cannot blur what is behind the window. Electron and Tauri can. The window
draws the blur, and the page must be clear where the blur shows.

Set `data-jn-material="native"` on `<html>`. The page's background is then clear, and a material
with `data-material-blending="behind-window"` draws no fill and no blur. The App Shell's sidebar
region has that attribute. Other materials, such as a toolbar over content, stay CSS glass. See
[Electron and Tauri](/shells/electron-and-tauri.md).

## Safe areas

The same file sets tokens for the space the device and the window keep.

| Token                                         | What it is                                                 |
| --------------------------------------------- | ---------------------------------------------------------- |
| `--jn-safe-top`, `-right`, `-bottom`, `-left` | The device's safe-area insets; 0 in a browser tab          |
| `--jn-titlebar-x`, `-y`, `-width`, `-height`  | The title bar area of an installed desktop PWA             |
| `--jn-window-controls-inset`                  | The room for a window's own controls at the start of a bar |

## Tokens

Each thickness is three variables. Change them on `:root` to tune the look.

| Variable                          | Default                                  |
| --------------------------------- | ---------------------------------------- |
| `--material-<thickness>-blur`     | 12px, 20px, 30px, 40px                   |
| `--material-<thickness>-saturate` | 1.8 (1.6 for `thick`)                    |
| `--material-<thickness>-opacity`  | 60%, 68%, 76%, 86%                       |
| `--material-highlight`            | The light on a material's top edge       |
| `--material-edge`                 | The line round a material                |
| `--material-scroll-edge`          | How far a soft scroll edge fades: 1.5rem |

Keep each opacity at 60% or more, or check the contrast of your text again.

## Limits

- Refraction (the bend of light at the edge of Apple's Liquid Glass) needs an SVG filter in
  `backdrop-filter`. Only Chromium supports that, so Joinery does not use it.
- The blur is on the material's `::before`, so the element is not the containing block of its fixed
  descendants. An element that has its own `::before` cannot be a material. Wrap it in an element,
  and make that element the material.
- A large blurred surface costs GPU time on a phone. Use glass on bars and panes, not on the
  full page.
