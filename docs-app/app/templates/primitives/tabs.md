# Tabs

A set of layered sections of content, known as tab panels, that show one at a time. It is
Radix's `Tabs`, and also covers ember-primitives'. This includes link tabs, the activation mode,
and the first tab selected when no value is given. It has no styles. The styled
[Tabs](/components/tabs.md) uses it.

<Example @name="tabs-headless" @title="Package managers" />

## Usage

```gts
import { Tabs } from '@ember-joinery/primitives/tabs'

<template>
  <Tabs @defaultValue="npm" @activationMode="manual" as |t|>
    <t.List aria-label="Install with your package manager">
      <t.Trigger @value="npm">npm</t.Trigger>
      <t.Trigger @value="pnpm">pnpm</t.Trigger>
    </t.List>
    <t.Content @value="npm">npm add @ember-joinery/primitives</t.Content>
    <t.Content @value="pnpm">pnpm add @ember-joinery/primitives</t.Content>
  </Tabs>
</template>
```

- **The value.** `@defaultValue` starts it, or `@value` and `@onValueChange` own it.
  `@onValueChange(value, previous)` also gets the value before, as ember-primitives' `@onChange`
  does. With neither, the first tab that is not disabled is selected, as in ember-primitives. As
  in Radix, `@defaultValue=""`, or a `@value` that no tab has, selects none.
- **Focus.** The tabs share one tab stop, on the [roving focus](/primitives/roving-focus.md).
  Tab enters on the selected tab. The arrows along `@orientation` move between tabs and wrap
  round (`@loop={{false}}` on the list stops them at the ends). Home and End go to the ends.
  Right to left (`@dir`, or the nearest `dir`), left and right swap.
- **Activation.** `@activationMode="automatic"` (the default) selects a tab as it takes focus.
  `"manual"` waits for Enter, Space or a click.
- **Panels.** A panel's block renders only while its tab is selected (or with `@forceMount`).
  The panel stays, `hidden`. A tab names its panel in `aria-controls` when the panel is there.
  Thus tabs work with no panels, as upstream's examples show them.
- Each part is a component (`t.List`, `t.Trigger`, `t.Content`, each with `@as`). Or use a
  modifier on an element of your own (`t.list`, `t.trigger`, `t.content`).

### Link tabs

A tab on a link (`<a href>`, or a `LinkTo`) is a link tab, ember-primitives' `Label.Link`. A
click selects it as it navigates. Focus never selects it, whatever the activation mode, because
focus does not navigate. Take the selection from the route, so the back button and deep links
keep it. Put the routed page in one panel with the selected value:

```gts
import Component from '@glimmer/component'
import { LinkTo } from '@ember/routing'
import { service } from '@ember/service'
import { Tabs } from '@ember-joinery/primitives/tabs'

export default class SettingsNav extends Component {
  @service router

  <template>
    <Tabs @value={{this.router.currentRouteName}} as |t|>
      <t.List aria-label="Settings">
        <LinkTo @route="profile" {{t.trigger value="profile"}}>Profile</LinkTo>
        <LinkTo @route="billing" {{t.trigger value="billing"}}>Billing</LinkTo>
      </t.List>
      <t.Content @value={{t.value}}>{{yield}}</t.Content>
    </Tabs>
  </template>
}
```

A disabled link tab gets `aria-disabled="true"`, and Joinery stops its clicks.

### From ember-primitives

ember-primitives' `<Tabs @label as |Tab|><Tab @label @content />` puts a tab and its panel in
one `Tab`. Here they are `t.Trigger` and `t.Content`, as in Radix. Its `@activeTab` and
`@onChange` are `@value` and `@onValueChange`. Its `@label` (or `Tab.Label`) is the list's
`aria-label` (or `aria-labelledby`). Tabs nest: each set keeps its own tabs, panels and arrow
keys.

### In a component

`TabsState` is the tabs' behaviour, for a component that renders its own parts, as the styled
one does. Its `listModifier()`, `triggerModifier()` and `contentModifier()` take a function that
adds to each part's spec. Thus a component can put its own classes on them:

```ts
import { TabsState } from '@ember-joinery/primitives/tabs'

class SettingsTabs extends Component {
  tabs = new TabsState({ defaultValue: () => 'account' })
  trigger = this.tabs.triggerModifier(spec => ({ ...spec, class: 'my-tab' }))
}
```

```gts
<div {{this.tabs.list}}>
  <button type="button" {{this.trigger value="account"}}>Account</button>
</div>
<div {{this.tabs.content value="account"}}>…</div>
```

## API

| Argument          | Type                                        | Default        | What it does                                      |
| ----------------- | ------------------------------------------- | -------------- | ------------------------------------------------- |
| `@defaultValue`   | `string`                                    | the first tab  | The tab selected first, uncontrolled              |
| `@value`          | `string`                                    |                | The selected tab, controlled                      |
| `@onValueChange`  | `(value: string, previous: string) => void` |                | Called with each new value, and the one before    |
| `@orientation`    | `"horizontal" \| "vertical"`                | `"horizontal"` | Which arrows move between tabs                    |
| `@activationMode` | `"automatic" \| "manual"`                   | `"automatic"`  | Whether focus selects a tab, or only a press      |
| `@dir`            | `"ltr" \| "rtl"`                            | the document's | The text direction                                |
| `@as`             | tag name                                    | `div`          | The tag to render                                 |
| `@name`           | `string`                                    |                | Its name, for `TabsHarness` (`data-test-jn-name`) |

It yields `t.List` (`@loop`, `@as`), `t.Trigger` (`@value`, `@disabled`, `@as`) and `t.Content`
(`@value`, `@forceMount`, `@as`). It also yields the modifiers `t.list`, `t.trigger` and
`t.content`, which take the same arguments. It also yields `t.value`, `t.isSelected(value)` and
`t.select(value)`.

| Part      | Attributes                                                                                                                 |
| --------- | -------------------------------------------------------------------------------------------------------------------------- |
| Root      | `data-orientation`, `dir` (with `@dir`)                                                                                    |
| t.List    | `role="tablist"`, `aria-orientation`, `data-orientation`, and the roving `tabindex`                                        |
| t.Trigger | `role="tab"`, `aria-selected`, `aria-controls`, `data-state` (`active` or `inactive`), `data-disabled`, `data-orientation` |
| t.Content | `role="tabpanel"`, `aria-labelledby`, `tabindex="0"`, `data-state`, `data-orientation`, `hidden` while inactive            |

## Testing

```ts
import { TabsHarness } from '@ember-joinery/test-support'

const install = new TabsHarness()
await install.focus('npm')
await install.press('ArrowRight')
await install.press('Enter')
await install.read('selected').should.equal('pnpm')
```

See the styled [Tabs](/components/tabs.md#testing) for every member.
