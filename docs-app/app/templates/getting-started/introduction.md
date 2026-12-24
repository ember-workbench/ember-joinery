# Introduction

Joinery is [shadcn/ui](https://ui.shadcn.com/) for Ember. It has every component on
ui.shadcn.com, written the modern Ember way. Each component is on a headless primitives layer and
has a test harness.

- **Components you compose.** Each component yields its parts
  (`<Dialog as |d|><d.Trigger>…</d.Trigger><d.Content>…`). A component can keep its own state.
  Or you can control the state, as in Radix, through `@open` and `@onOpenChange` or `@value` and
  `@onValueChange`. Every part takes `@as` for another tag, or a modifier for your own element
  (`<LinkTo {{d.trigger}}>`), as upstream's `asChild` does.
- **shadcn's design, compiled.** The styles are shadcn's own eight style sheets, ported. The
  theme tokens use shadcn's names, so you can paste in any shadcn theme with no change. The CSS
  ships compiled, so Tailwind is optional.
- **Headless primitives.** `@ember-joinery/primitives` is the unstyled, accessible behaviour
  underneath, including everything [ember-primitives](https://github.com/universal-ember/ember-primitives)
  offers. Use it on its own when you bring your own styles.
- **A harness for every component.** `@ember-joinery/test-support` drives each component as a
  user does. It reads the component's state through ARIA, so every test also checks the ARIA
  contract.
- **Accessible.** WCAG 2.2 AA, the WAI-ARIA keyboard patterns, and right-to-left layouts, with
  an axe audit in every test. See [Accessibility](/accessibility/index.md).

<div class="callout">

**Joinery 1.0.0 is in review.** All the components are complete, but nothing is on npm yet. The
packages publish after the release merges. The plan, and every decision behind it, is in
[docs/prd/2026-11-11-joinery-plan/index.html](https://ember-workbench.dev/joinery/docs/prd/2026-11-11-joinery-plan/index.html).

</div>

## Live examples

Every example in this guide is live, and a test covers each one.

<Example @name="introduction" @title="A first example" />

**Preview** shows the example running. **Template** shows its exact source. **Test** shows the
test that covers it. Write your tests the same way.

Each component page shows a port of every example on its
[ui.shadcn.com](https://ui.shadcn.com/docs/components) page. The switchers above a preview change
its style, base colour and radius. They also show it light or dark, right to left, and at a
phone's width.

## The packages

| Package                       | What it holds                                                                                                                                                            |
| ----------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `@ember-joinery/ember`        | The styled components, their CSS and the theme tokens                                                                                                                    |
| `@ember-joinery/primitives`   | The headless behaviour, and ember-primitives' utilities                                                                                                                  |
| `@ember-joinery/test-support` | A harness for every component and primitive, and the testing helpers                                                                                                     |
| `ember-joinery`               | The CLI: `npx ember-joinery add` copies a component's source into your app, and updates it                                                                               |
| Opt-in add-ons                | Chart, Carousel, Data Table, Code Block, File Upload, Rich Text Editor, Power Calendar, Masked and Phone Input, and the Formwright bridge, each a package on its library |

## Where to next

- [Installation](/getting-started/installation.md): add Joinery to a Vite, classic or Tailwind
  app.
- [Copy components](/getting-started/copy.md): copy a component's source into your app, so that
  you can change it, and update it later.
- [Theming](/getting-started/theming.md), [Styles](/getting-started/styles.md) and the
  [Theme Builder](/getting-started/theme-builder.md): make Joinery look like your app.
- [Dark mode](/getting-started/dark-mode.md).
- [Accessibility](/accessibility/index.md): what each component does for you, and how to test it.
- [Internationalization](/internationalization/index.md): the components' strings in your
  app's language, and [RTL](/internationalization/rtl.md).
- [Testing](/getting-started/testing.md): harnesses, page objects and the selectors.
- [Components](/components/index.md): every component, A to Z.
- [Primitives](/primitives/index.md): the headless layer, and the utilities that come with it.
- [Charts](/charts/index.md), [Blocks](/blocks/index.md) and
  [Formwright](/formwright/index.md).
- [API reference](/reference/index.md): every package's API, generated from its types.
