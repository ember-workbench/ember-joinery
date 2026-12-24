# Settings

Settings with a sub-navigation and annotated sections.

<Example @name="web-settings" @title="web-settings" @block={{true}} @blockHeight={{800}} />

The shell is an [App Shell](/components/app-shell.md) with a header and a sub-navigation in its
sidebar region. The content is a settings [Page](/components/page.md). Each sub-page has annotated
sections. A section has a title and a description on one side. The [Fields](/components/field.md) in
a [Card](/components/card.md) are on the other side. The fields are [Input](/components/input.md),
[Textarea](/components/textarea.md), [Select](/components/select.md) and
[Switch](/components/switch.md).

Pick 375 to see the shell on a phone. Press Glass to see the shell as glass.

## Installation

No package exports the shells. Copy the files from the Template tab into your app. The
shell uses these packages:

```bash
pnpm add @ember-joinery/ember lucide
```

The shell uses Tailwind utilities for its layout. See
[Installation](/getting-started/installation.md) for a Tailwind app.

## Files

| File                                 | What it is                                                             |
| ------------------------------------ | ---------------------------------------------------------------------- |
| `web-settings.gts`                   | The page: the shell, the sub-navigation and the `Page` of one sub-page |
| `web-settings/annotated-section.gts` | `AnnotatedSection`: a title and a description beside a card of fields  |
| `web-settings/profile.gts`           | The Profile sub-page: the public profile and the contact fields        |
| `web-settings/account.gts`           | The Account sub-page: the password, the second factor and the deletion |
| `web-settings/notifications.gts`     | The Notifications sub-page: lists of switches, and the digest          |
| `web-settings/billing.gts`           | The Billing sub-page: the plan, the payment method and the invoices    |
| `web-settings/team.gts`              | The Team sub-page: the members and the invitation field                |
| `web-settings/data.ts`               | The sections of the sub-navigation and the sample data                 |

## Phone mode

This shell uses the **stack** mode. Below the `md` breakpoint, the first screen is the list of
sections at the full width. When the user picks a section, its page replaces the list. The
`Page`'s `Nav` then has a back button that shows the list again. The shell has no tab bar,
because the settings are one section of an app.

The page component keeps this choice in the `picked` property. A wide window does not read it: the
list and the page show together.

## Glass

The header and the sub-navigation are materials (`@material={{true}}` on the shell's `Sidebar`).
The page scrolls below the sticky header. The content and the cards stay opaque. See
[Materials](/getting-started/materials.md).

## With the router

Make each sub-page a route. Render the `Page` in the parent route's template, with
`{{outlet}}` as its body. Replace each link of the sub-navigation with a `LinkTo`. It sets
`aria-current="page"` on the current link.

```gts
<LinkTo @route="settings.notifications" class="…">Notifications</LinkTo>
```

On a phone, the list of sections is the `settings.index` route. The back button is a `LinkTo` to
that route.

## Accessibility

- The sub-navigation is a `<nav>` with the name `Settings`. The current link has
  `aria-current="page"`.
- The page has one `<h1>`: the title of the sub-page. On a phone, the list of sections has the
  `<h1>` while it shows.
- Each annotated section has an `<h2>`. Each control has a label (`FieldLabel` with `for`).
- The back button has a name (`aria-label="All settings"`). On a phone, each link and each
  button is 44px tall or more.

## Testing

The shell's test uses `AppShellHarness` as the base of a page object. The test also uses
`PageHarness`, `InputHarness`, `SwitchHarness` and `ButtonHarness`. See the Test tab. The test
covers the desktop layout, the phone's stack at 375px, the right-to-left layout and the materials.
