# Breadcrumb

The path to the current page. It is ember-primitives' `Breadcrumb`: a `nav` with a name for
assistive technology, around an ordered list of crumbs. It yields a `Separator` that assistive
technology skips. It has no styles. The styled [Breadcrumb](/components/breadcrumb.md) has the
same anatomy and uses this separator.

<Example @name="breadcrumb-headless" @title="Home / Docs / Breadcrumb" />

## Usage

```gts
import { Breadcrumb } from '@ember-joinery/primitives/breadcrumb'

<template>
  <Breadcrumb as |b|>
    <li><a href="/">Home</a></li>
    <b.Separator>/</b.Separator>
    <li><a href="/docs">Docs</a></li>
    <b.Separator>/</b.Separator>
    <li aria-current="page">Breadcrumb</li>
  </Breadcrumb>
</template>
```

Mark the current page's crumb with `aria-current="page"`. The module also exports
`BreadcrumbSeparator`, the yielded separator. For an element of your own,
`breadcrumbSeparatorAria()` returns its ARIA.

## API

| Argument | Type     | Default        | What it does                                            |
| -------- | -------- | -------------- | ------------------------------------------------------- |
| `@label` | `string` | `"Breadcrumb"` | What the navigation is called (`aria-label`)            |
| `@name`  | `string` |                | Its name, for `BreadcrumbHarness` (`data-test-jn-name`) |

It renders `<nav><ol>`. It takes attributes on the `nav`. It yields `b.Separator`: an `li` (or
`@as`) with `role="presentation"` and `aria-hidden="true"` that shows its block.

## Accessibility

The `nav` is a landmark with a name, so a screen reader user can jump to it. The list tells them
how many crumbs there are. The separators are hidden, so the screen reader reads only the
crumbs.

## Testing

```ts
import { BreadcrumbHarness } from '@ember-joinery/test-support'

const path = new BreadcrumbHarness()
path.items // ['Home', 'Docs', 'Breadcrumb']
path.current // 'Breadcrumb'
await path.clickLink('Docs')
```

See the styled [Breadcrumb](/components/breadcrumb.md#testing) for every member.
