# Dark Mode

Adding dark mode to your app.

Joinery's dark mode is shadcn's. Each token of the theme has a dark value, set on the `dark`
class. Thus, `dark` on `<html>` turns the whole page dark. On any other element, the class turns
only the part of the page inside that element dark.

shadcn's pages add a theme provider for each framework. Joinery has one for every Ember app:
`ColorScheme`, from [`@ember-joinery/primitives/color-scheme`](/primitives/color-scheme.md). It
follows the system, saves the user's choice and keeps tabs in sync. It also sets the class and
the `color-scheme` property, which the browser's own controls and scrollbars follow.

<Example @name="dark-mode-toggle" @title="A mode toggle" @align="start" />

## Apply the choice when the app boots

The app owns `ColorScheme`, so there is one for each app (and each test). It applies itself the
first time that code asks for it. Thus, ask for it in the application route. If the defaults do
not suit your app, configure it there:

```ts
// app/routes/application.ts
import Route from '@ember/routing/route'
import { colorScheme } from '@ember-joinery/primitives/color-scheme'

export default class ApplicationRoute extends Route {
  beforeModel() {
    colorScheme(this).configure({ storageKey: 'my-app-theme' })
  }
}
```

A dark page can show light for a moment while the app loads. To prevent this, apply the saved
choice before the app loads. Put the output of `colorSchemeScript()` in a `<script>` in the
`<head>` of `index.html`. Use the same options, if you configured any.

## Add a mode toggle

Put a mode toggle on your site, as the example above does. It is an outline icon
[Button](/components/button.md) that opens a [Dropdown Menu](/components/dropdown-menu.md) of
Light, Dark and System. Each item calls `scheme.set` with its choice. That call changes the
preference, saves it and applies it. A plain switch between the two modes needs less code:

```gts
import { on } from '@ember/modifier'
import { Button } from '@ember-joinery/ember'
import { ColorScheme } from '@ember-joinery/primitives/color-scheme'
import { service } from '@ember-joinery/primitives/service'

<template>
  {{#let (service ColorScheme) as |scheme|}}
    <Button @variant="outline" {{on "click" scheme.toggle}}>
      {{if scheme.isDark "Light mode" "Dark mode"}}
    </Button>
  {{/let}}
</template>
```

`scheme.current` is the scheme in effect, `light` or `dark`. `scheme.preference` is what the
user chose, `system` included. The [Color Scheme](/primitives/color-scheme.md) page has the rest
of its API.

## Styling for dark mode

Joinery's components need nothing more: their colours are the tokens. For your own CSS, also
use the tokens (`background: var(--card)`), so that your CSS follows the mode. In a Tailwind app,
Joinery's `tailwind.css` adds shadcn's `dark:` variant. It matches inside the `dark` class, so
`dark:bg-input/30` works as on ui.shadcn.com. The example's icons use it: when the page is dark,
the sun turns away and the moon turns in.

The [Theme Builder](/getting-started/theme-builder.md) edits the dark tokens next to the light
tokens. Every example's frame has a Dark switch, which shows only that example dark.

## Testing

Each test gets its own `ColorScheme`, which puts `<html>` back when the test ends.
`setupColorScheme` also isolates the two things that are not per test, the machine's own
preference and the saved choice:

```ts
import { DocumentHarness, setupColorScheme } from '@ember-joinery/test-support'

module('dark mode', function (hooks) {
  setupRenderingTest(hooks)
  const system = setupColorScheme(hooks, { system: 'light' })

  test('it follows the system', async function () {
    await render(<template><ModeToggle /></template>)
    system.setSystem('dark') // as switching the OS to dark mode
    await settled()
    await new DocumentHarness().classesOf('html').should.include('dark')
  })
})
```

The example's **Test** tab has the whole test, with the menu.

## Upstream

shadcn/ui's [Dark Mode](https://ui.shadcn.com/docs/dark-mode/vite) page for Vite, from
`apps/v4/content/docs/dark-mode/vite.mdx` at shadcn-ui/ui@8ab2771. Its theme provider is
`ColorScheme` here, and its `components/mode-toggle.tsx` is the example above.
