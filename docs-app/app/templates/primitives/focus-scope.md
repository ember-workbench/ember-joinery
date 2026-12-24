# Focus Scope

A focus scope moves focus into a part when the part appears. It can keep focus there. When the
part goes, it gives focus back. A dialog, a sheet or a modal menu needs this. It is Radix's
`FocusScope`. It does the focus trap that ember-primitives gets from tabster's Modalizer.

<Example @name="focus-scope-trap" @title="A trapped panel" />

## Usage

```gts
import { FocusScope } from '@ember-joinery/primitives/focus-scope'

<template>
  {{#if this.open}}
    <FocusScope @trapped={{true}} @loop={{true}} role="dialog" aria-label="Edit profile">
      …
    </FocusScope>
  {{/if}}
</template>
```

- **When it appears**, focus moves to its first tabbable element that is not a link. If that
  element is an input, the scope selects its text. If there is no such element, focus moves to
  the scope itself. If focus is already inside, it stays.
- **`@loop`**: Tab from the last element goes to the first, and Shift+Tab from the first to
  the last.
- **`@trapped`**: Tab and Shift+Tab stop at the edges. Focus that leaves any other way (a click
  outside, a script) comes back to the last focused element inside. When the focused element
  goes away, focus goes to the scope. While it traps, two invisible focus guards sit at the ends
  of `<body>`, as Radix's do. Thus a Tab past the end of the page lands on something that the
  trap can see.
- **When it goes**, focus returns to the element that had it when the scope appeared: the
  button that opened the dialog. It waits until the element has gone, as Radix does.

Scopes stack. A scope that appears while another is active pauses the older one. The older one
traps again when the newer one goes. Thus a dialog that opens from a dialog works.

You can do the same on any element, with a modifier, or from a component's own code:

```gts
import { focusScope, createFocusScope } from '@ember-joinery/primitives/focus-scope'

<template>
  <div role="dialog" aria-label="Edit" {{focusScope trapped=true loop=true}}>…</div>
</template>
```

```ts
const scope = createFocusScope(element, { trapped: true })
scope.update({ trapped: false })
scope.destroy() // focus returns
```

The modifier gives the element `tabindex="-1"` when it has no tabindex of its own. Then it can
take focus when it holds nothing else that can. With `createFocusScope`, give it one yourself.

`addFocusGuards()` adds only the guards, for an overlay that is not trapped but needs to see
focus leave it. It returns the function that releases them. The guards go when the last holder
releases them.

## API

| Argument              | Type                     | Default | What it does                                                  |
| --------------------- | ------------------------ | ------- | ------------------------------------------------------------- |
| `@trapped`            | `boolean`                | `false` | Keep focus inside                                             |
| `@loop`               | `boolean`                | `false` | Tab goes round from the last element to the first, and back   |
| `@onMountAutoFocus`   | `(event: Event) => void` |         | Before focus moves in; `preventDefault()` to move it yourself |
| `@onUnmountAutoFocus` | `(event: Event) => void` |         | Before focus returns; `preventDefault()` to send it elsewhere |
| `@as`                 | tag name                 | `div`   | The tag to render                                             |

The modifier takes the same arguments without the `@`. The element has `tabindex="-1"` and
`data-slot="focus-scope"`, and takes attributes.

## Keyboard interactions

| Key       | What it does                                                                          |
| --------- | ------------------------------------------------------------------------------------- |
| Tab       | The next tabbable element; from the last, the first (`@loop`) or nowhere (`@trapped`) |
| Shift+Tab | The previous one; from the first, the last (`@loop`) or nowhere (`@trapped`)          |

## Accessibility

A trapped scope is for modal content, such as a dialog. Give it the role and the label that say
so. Content outside must be inert while it is open. A `<dialog>` that you open with
`showModal()` does this. A focus scope only keeps the keyboard in.

## Testing

`FocusScope` wraps content, like `DirectionProvider`, so it is not a component root for the
harnesses. The parts inside belong to the component around them. Test it through that component.
Press Tab with `tab()` from `@ember-joinery/test-support` (see [Focus](/primitives/focus.md)):

```ts
await dialog.open()
await dialog.isFocusedAt('firstField').should.be.true()
await tab({ shift: true })
await dialog.isFocusedAt('saveButton').should.be.true()
await dialog.close()
await dialog.isFocusedAt('trigger').should.be.true()
```

Focus returns after the scope's element has gone. `settled()` waits for it, so a test needs no
timers.
