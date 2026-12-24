# Controllable State

With every Joinery component that has state, you can choose who owns the state, as with Radix's
components. Leave it to the component, with an optional starting value. Or own it yourself, and
let the component ask you to change it. `controllable-state` is the helper that gives a
component both.

<Example @name="controllable-state-disclosure" @title="Uncontrolled and controlled" />

## The pattern

A state named `open` reads three arguments:

| Argument        | What it does                                                                 |
| --------------- | ---------------------------------------------------------------------------- |
| `@open`         | Controls the state. While you pass anything but `undefined`, it is the state |
| `@defaultOpen`  | The starting value when you do not control it                                |
| `@onOpenChange` | Called with each new value, controlled or not                                |

The same is true for `@value`, `@defaultValue` and `@onValueChange`, or `@checked`,
`@defaultChecked` and `@onCheckedChange`. When you control the state, a change happens only when
you pass the new value back. Thus you can refuse a change. The callback never fires for a value
that did not change.

## Usage

```gts
import Component from '@glimmer/component'
import { on } from '@ember/modifier'
import { controllable, type ControllableArgs } from '@ember-joinery/primitives/controllable-state'

class Disclosure extends Component<{ Args: ControllableArgs<'open', boolean> }> {
  // reads @open, @defaultOpen and @onOpenChange; false when neither is given
  open = controllable(this, 'open', false)

  toggle = () => this.open.set(open => !open)

  <template>
    <button
      type="button"
      aria-expanded={{if this.open.value "true" "false"}}
      {{on "click" this.toggle}}
    >
      Details
    </button>
  </template>
}
```

For state that is not a component's arguments, build a `ControllableState` from functions:

```ts
import { ControllableState } from '@ember-joinery/primitives/controllable-state'

const selected = new ControllableState({
  value: () => this.args.selected,
  defaultValue: () => this.args.defaultSelected,
  onChange: () => this.args.onSelectedChange,
  fallback: [],
})
```

## API

| Member         | What it is                                                                          |
| -------------- | ----------------------------------------------------------------------------------- |
| `value`        | The current value (tracked)                                                         |
| `set(next)`    | Asks for a new value, or an updater `(current) => next`                             |
| `isControlled` | Whether the caller passes a value now                                               |
| `controllable` | `controllable(component, name, fallback)`: a `ControllableState` from its arguments |

The state reads its default only once, when something first reads the state. A component that
switches between controlled and uncontrolled during its life gets a warning, as in React.

The name that you give `controllable` must be one of the component's arguments. The state takes
the type of that argument, so `controllable(this, 'opn', false)` does not compile.

## Testing

A component's harness drives it the same way, whoever owns the state. Test both ways. Leave the
state to the component, and check that it changes. Then control it, and check the callback. Also
check that a refused change does not happen.
