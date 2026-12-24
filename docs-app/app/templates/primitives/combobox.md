# Combobox

An input with a list of suggestions, as Base UI's `Combobox`. The text that the user types
filters the items. The arrow keys highlight an item while focus stays in the input. Enter or a
press chooses it. It has no styles. The styled [Combobox](/components/combobox.md) uses it.

<Example @name="combobox-headless" @title="A combobox of your own" />

## Usage

```gts
import { Combobox } from '@ember-joinery/primitives/combobox'

<template>
  <Combobox @items={{this.fruits}} as |c|>
    <c.Input aria-label="Fruit" />
    <c.Trigger aria-label="Show fruits">▼</c.Trigger>
    <c.Clear aria-label="Clear" />
    <c.Content @align="start" @sideOffset={{4}}>
      <c.Empty>No fruit matches.</c.Empty>
      <c.List as |fruit|>
        <c.Item @value={{fruit}} as |item|>
          {{fruit}}
          <item.ItemIndicator>✓</item.ItemIndicator>
        </c.Item>
      </c.List>
    </c.Content>
  </Combobox>
</template>
```

- **Items.** `@items` is a list of items, or of groups (`{ value, items }`). The List yields
  them one at a time. A Group yields its own `Collection`. The text of an item is its `label`,
  its `value` or the item itself. `@itemToStringLabel` can give another text.
- **Filtering.** The default filter finds the query anywhere in the label. Its `Intl.Collator`
  ignores case, accents and punctuation. A single combobox whose input shows the label of its
  value shows every item until the user types. `@filter` takes your own filter, and
  `@filter={{null}}` shows `@items` with no filter. Use that for results that you fetch when
  `@onInputValueChange` gives you the query. `@limit` sets the maximum length of the list.
- **One or several.** The value is one item (or `null`). With `@multiple`, it is an array, shown
  in chips. Put `{{c.chips}}` on their container, and `c.Chip` for each chip. A chip yields its
  `Remove` button. Backspace in the empty input removes the last chip, and the arrows move
  between the chips.
- **The input inside the popup.** Put `c.Input` inside `c.Content`, and the trigger becomes the
  combobox. The popup is then a `dialog` that the trigger names. When the popup opens, focus
  moves to the input. When it closes, focus goes back to the trigger. The input starts empty
  each time.
- **Placement.** The popup goes below the input, or below the trigger when the input is inside
  the popup. Or it goes against `@anchor`. It has Base UI's custom properties (`--anchor-width`,
  `--available-height`…).
- **Dismissal.** Escape, a press outside, or focus that leaves it closes the popup. Escape on
  the closed list clears the input and the value. It is not modal: the page stays as it is.
- **Forms.** With `@formName`, hidden inputs hold each value. For an object,
  `@itemToStringValue` gives the value.

## From Base UI

The combobox yields Base UI's parts under their names. But `Positioner`, `Popup` and `Portal`
are one `Content`, in the top layer. `GroupLabel` is `GroupLabel` here, and `Label` in the
styled Combobox, as shadcn names it. The combobox hides the separator from assistive technology,
because a listbox must not hold a `role="separator"`. Base UI's `name` is `@formName`, and
`@name` names it for `ComboboxHarness`. Its props are arguments: `items`, `value`, `inputValue`,
`open`, `multiple`, `autoHighlight`, `filter`, `itemToStringLabel`…
