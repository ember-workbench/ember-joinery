# System Rail

Whether the screen has a system rail. The iPhone Duo outer screen has one: its system controls
are in a rail at the right, and Safari lets the page draw under it. The
[shell toolbar](/components/app-shell.md#toolbar) uses it. Joinery's own.

<Example @name="system-rail-status" @title="Does this screen have a rail?" />

## Usage

```gts
import Component from '@glimmer/component'
import { systemRail } from '@ember-joinery/primitives/system-rail'

export default class Status extends Component {
  rail = systemRail(this)

  <template>{{if this.rail.matches "Rail" "No rail"}}</template>
}
```

`systemRail(parent)` follows the screen until `parent` is destroyed. Reading `matches` is
reactive, so the template changes when the user turns the phone.

WebKit gives no device check and no value for the rail. But Safari gives the rail as the safe
area at the right: 84px, and 0 at the left, in portrait and in landscape. Other iPhones have no
side insets in portrait, and the same inset at each side in landscape. So `isRailInset(left,
right)` is true for a large inset at the right only. CSS gives the safe areas only through
`env()`, so a hidden probe element reads them, again after each `resize`.

## API

| Export                      | What it is                                                                                                           |
| --------------------------- | -------------------------------------------------------------------------------------------------------------------- |
| `systemRail(parent, view?)` | `{ matches }`, followed until `parent` is destroyed. `view` is the window to read; without one, `matches` is `false` |
| `isRailInset(left, right)`  | Whether these safe-area insets, in pixels, are a rail at the right                                                   |
