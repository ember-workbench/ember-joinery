# Body Class

`{{bodyClass}}` puts classes on `<body>` while it renders. It takes them off when it stops. In a
route's template, the classes stay on `<body>` while that route shows. It is ember-primitives'
`bodyClass` (from ember-set-body-class).

<Example @name="body-class-lock-scroll" @title="Locking the page's scrolling" />

## Usage

```gts
import { bodyClass } from '@ember-joinery/primitives/body-class'

<template>
  {{bodyClass "settings-page"}}
  {{bodyClass (if this.menuOpen "menu-open")}}
</template>
```

The argument is reactive. It takes several classes, separated by spaces. Several helpers can ask
for the same class. The class stays until no helper asks for it.

## API

| Argument  | Type                          | What it does                                    |
| --------- | ----------------------------- | ----------------------------------------------- |
| (classes) | `string \| undefined \| null` | The classes to put on `<body>`, space-separated |

### From ember-primitives

ember-primitives' default export, `BodyClass`, is the named `bodyClass` here. There are two
other differences. First, a class that `<body>` already had (from `index.html`, or your own
code) stays. It stays even when a helper asked for it too, but ember-primitives takes it off.
Second, the classes apply when the helper renders, not on the next animation frame.

## Testing

The classes are on `document.body`:
`await new DocumentHarness().classesOf('body').should.include('menu-open')`. They come off when
the test tears down its render, so no class stays for the next test.
