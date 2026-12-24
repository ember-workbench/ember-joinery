# Accessibility

How Joinery meets WCAG 2.2 AA, and how its tests check it.

Joinery's components target WCAG 2.2 AA. Each component follows the WAI-ARIA Authoring Practices
pattern for its role. The pattern covers the roles, states and properties, the keyboard
interactions and the focus management. Every test ends in an axe audit. On every pull request,
the audits check the guide's examples, the components' tests and the pages of this guide.
[Testing](/accessibility/testing.md) shows how to check the same in your app.

## What each component does for you

- **Keyboard.** Every component works without a pointer. Its page lists its keys under
  "Keyboard interactions". Arrows, Home and End move in menus, tabs, radio groups and sliders.
  Typeahead works in menus and selects. Escape closes what opens.
- **Focus.** Dialogs, sheets, drawers and popovers move focus in when they open. They keep
  focus inside while they are modal. When they close, they give focus back to their trigger.
- **Names and states.** Each component sets labels, descriptions, `aria-expanded`,
  `aria-selected`, `aria-checked`, `aria-invalid` and the other attributes from its state. Thus,
  assistive technology hears what a sighted user sees.
- **A modal page is inert.** While a modal dialog or menu is open, the rest of the page is
  `inert`. Until the modal closes, a user cannot click, focus or read the rest of the page.
- **Right to left.** The keyboard follows the direction, as the layout does. See
  [RTL](/internationalization/rtl.md).

Each component's page has an "Accessibility" section for anything beyond its pattern.

## Where Joinery parts from upstream

Joinery keeps shadcn/ui's pixels. Where upstream's markup does not meet WCAG, Joinery fixes the
markup and keeps the look:

- **Progress** announces its value. Upstream's Progress does not set its value, so it always
  reads as indeterminate.
- **Table** joins the tab order while it scrolls and holds nothing focusable. Thus, a keyboard
  can scroll a wide table.
- **Dropdown Menu** and **Context Menu** make the page inert while they are modal. Radix
  hides the page with `aria-hidden` and leaves its buttons focusable.
- **Data Table** puts its sort on the header cell, in `aria-sort`, as the APG's sortable table
  does.

## Colour contrast

In shadcn's light themes, two of upstream's colours do not meet the 4.5:1 that AA asks of small
text. They are [Kbd](/components/kbd.md)'s keys and the destructive [Badge](/components/badge.md).
Joinery keeps upstream's colours. Each of those pages has the CSS that meets AA. The audits still
check everything around them.

Upstream's colour for the description of a destructive [Alert](/components/alert.md) also does
not meet AA. It is 90% of `--destructive`, which is 4.49:1 in the light themes. Joinery changes
this one colour to the full `--destructive`, which is 4.76:1.
