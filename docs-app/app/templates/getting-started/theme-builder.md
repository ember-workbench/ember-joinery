# Theme Builder

Pick a style and a base colour. Set the radius. Edit any of shadcn's tokens, light and dark.
Every component below changes as you type. Then copy the CSS into your app. The Theme Builder is
the guide's counterpart to [ui.shadcn.com/create](https://ui.shadcn.com/create), for Joinery's
eight styles and seven base colours.

<ThemeBuilder />

## Using your theme

The CSS has every token, light on `:root` and dark on `.dark`, as shadcn's own themes do. Thus,
it takes the place of `tokens.css`. Save it in your app, for example as `app/styles/theme.css`.
Import it with the style's sheet:

```ts
// app/app.ts
import './styles/theme.css'
import '@ember-joinery/ember/styles/lyra.css' // or joinery.css, for Nova
```

Joinery's rules are in the `joinery` cascade layer, and your theme is not. Thus, your theme's
tokens win, wherever you import the theme. [Theming](/getting-started/theming.md) explains each
token. [Styles](/getting-started/styles.md) explains what each style changes. A token that you
add, such as a `--warning`, goes in the same blocks. See
[Adding tokens](/getting-started/theming.md#adding-tokens).

## What the builder shows

It shows the first example of each component page, in the style, base colour, radius and tokens
you pick. Overlays (dialogs, menus, popovers, toasts) also open in the theme. When you pick a
colour with a swatch, the builder writes it as `oklch(…)`, the form of shadcn's tokens. The
swatch itself shows the nearest colour that your screen can show, and no transparency. Thus,
edit a token such as the dark `--border` (`oklch(1 0 0 / 10%)`) as text.
