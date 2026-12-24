# Testing

Check in your app's tests what Joinery checks in its own.

`@ember-joinery/test-support`'s harnesses read a component's state through ARIA, as a screen
reader does. For example, a dialog is open when its trigger says `aria-expanded="true"`. An
option is chosen when it says `aria-selected`. Thus, a test that uses the harnesses also checks
the ARIA contract. The test fails when what assistive technology hears stops matching what the
test drove.

The harnesses also drive the keyboard as a user does, with `tab()`, `pressKey()` and
`pressEscape()`. Thus, a test can follow a component's keyboard pattern and where focus goes.

End each test in an axe audit with
[ember-a11y-testing](https://github.com/ember-a11y/ember-a11y-testing), as Joinery's own tests
do:

```bash
pnpm add --save-dev ember-a11y-testing
```

```ts
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DialogHarness } from '@ember-joinery/test-support'

test('the dialog opens and closes', async function (assert) {
  // … render it
  const dialog = new DialogHarness('edit-profile')
  await dialog.open()
  await a11yAudit()
  await dialog.close()
  await dialog.isFocusedAt('trigger').should.be.true() // focus went back
})
```

Audit the component when it is open and when it is closed. A dialog's content, a menu's items
and a popover's panel are on the page only while they show. To turn off a rule that your page
cannot meet, give axe's options to `a11yAudit()`. Give the reason next to it.

[Testing](/getting-started/testing.md) has the harnesses, page objects and the keyboard and focus
helpers.
