# Testing

`@ember-joinery/test-support` has a harness for every Joinery component and primitive. A
harness finds its component by the `data-test-jn-*` attributes that every component renders. It
reads the component's state through ARIA, as a screen reader does. It drives the component as a
user does: clicks, keys, typing and the pointer. Thus, a test that uses harnesses also checks the
ARIA contract. The test keeps working when the markup inside a component changes.

Harnesses also work on [copied components](/getting-started/copy.md). A copy renders the same
`data-test-jn-*` attributes. Thus, `DialogHarness` drives your copy of the Dialog as it drives
the package's Dialog.

Every example in this guide has a **Test** tab with the test that covers it. The Dialog's test is a
page object, as below:

<Example @name="dialog-demo" @title="A dialog, and its test" />

## Installation

```bash
pnpm add --save-dev @ember-joinery/test-support @harnessed-ts/should
```

Then import `@harnessed-ts/should/register` once, at the top of `tests/test-helper.ts`:

```ts
import '@harnessed-ts/should/register'
```

The package works with `@ember/test-helpers` 5 and later, under QUnit or Vitest. The guide's
tests and Joinery's own tests end in an axe audit with
[ember-a11y-testing](https://github.com/ember-a11y/ember-a11y-testing)'s `a11yAudit()`. Do the
same in your tests. [Accessibility → Testing](/accessibility/testing.md) shows how.

## Harnesses

A harness drives one instance of a component. Make one with the component's `@name`, or with
nothing for the first instance in the test:

```ts
import { ButtonHarness, DialogHarness } from '@ember-joinery/test-support'

const dialog = new DialogHarness('edit-profile') // <Dialog @name="edit-profile">
const first = new ButtonHarness() // the first Button in the test
const third = new ButtonHarness({ index: 2 }) // by position
const save = new ButtonHarness({ name: 'save', within: dialog }) // inside another harness
const all = ButtonHarness.findAll() // one harness per Button in the test
```

A harness finds its component again each time you read it. Thus, you can make the harness
before the component renders, and the harness stays valid across re-renders. `harness.element`
is the component's root, and it throws when the component is not rendered. `harness.exists`
tells whether the component is rendered, and does not throw. A harness that points at a
different component fails with a message that says so: `the component
named "more" is a "menu"; this harness drives "disclosure"`.

## Assertions with `should`

Every Joinery harness is a [Harnessed](https://ember-workbench.dev/harnessed/guide/) `ComponentHarness`
from `@harnessed-ts/core`, so a test asserts with `@harnessed-ts/should`. Await every assertion:

```ts
import { the } from '@ember-joinery/test-support'

await dialog.read('label').should.equal('Edit profile') // a getter
await faq.read('title', 'item-1').should.equal('Is it accessible?') // a method, with its arguments
await dialog.textOf('trigger').should.equal('Open Dialog') // the text of an element getter
await dialog.attributeOf('trigger', 'aria-expanded').should.equal('true')
await dialog.isFocusedAt('trigger').should.be.true()
await dialog.should.be.absent() // the component is not rendered
await the(submitted).should.eql([['name', 'Ada']]) // a value the test keeps itself
```

`read(key, ...args)` gives a getter's value, or what a method returns, as a promise with a
`should`. `textOf()`, `attributeOf()`, `classesOf()`, `tagNameOf()`, `styleOf()` and
`isFocusedAt()` read an element getter of the harness, such as `trigger`. With `'element'`, or
with no key, they read the root. `locate()` and `self` give a Harnessed query. `the()` gives a
`should` to a value that is not on the page.

Each component's page lists its harness's members under **Testing**. The
[test-support reference](/reference/test-support.md) documents every harness, generated from
its types.

## Page objects

Describe a part of your app once, as a harness subclass. `@child` declares the components
inside it. `static named` declares the `@name` that it finds by default:

```ts
import { ButtonHarness, DialogHarness, InputHarness, child } from '@ember-joinery/test-support'

class EditProfile extends DialogHarness {
  static named = 'edit-profile'

  @child(InputHarness, 'name') declare name: InputHarness // <Input @name="name">
  @child(ButtonHarness, 'save') declare save: ButtonHarness
  @child(ButtonHarness, { index: 1 }) declare second: ButtonHarness // by position
}

const dialog = new EditProfile()
await dialog.open()
await dialog.name.fillIn('Ada')
await dialog.save.click()
await dialog.read('isOpen').should.be.false()
await dialog.isFocusedAt('trigger').should.be.true() // focus went back
```

The harness makes each child the first time you read it, and keeps it. `dialog.save` is the same
object for the life of `dialog`. Without a name, a child is the class's `static named`, or else
the first instance. A child searches only inside its parent: the parent's root and every
part of the parent, at any depth. The search includes a part that renders outside the root
(see [the top layer](#portals-and-the-top-layer)).

With Ember's legacy decorators, write `declare` (TypeScript) or a bare field (JavaScript). With
standard decorators, write `accessor`. For a one-off lookup, `find()` makes a new harness on each
call. `findAll()` makes one for each instance:

```ts
await dialog.find(ButtonHarness, 'cancel').click()
dialog.findAll(ButtonHarness).length // the buttons inside the dialog
```

To describe a form that you built with [Formwright](/formwright/index.md), use Formwright's
`FormHarness` and Joinery's field harnesses. `@form` puts the form in a page object. See
[Formwright's Testing](/formwright/testing.md).

## Writing a harness

Extend `Harness`. Name the component that it drives in `static component` (its `data-test-jn`
value). Read state through ARIA. Drive the component as a user does:

```ts
import { Harness } from '@ember-joinery/test-support'

export class DisclosureHarness extends Harness {
  static component = 'disclosure'

  get trigger(): HTMLButtonElement {
    return this.part<HTMLButtonElement>('trigger')
  }

  get isOpen(): boolean {
    return this.trigger.getAttribute('aria-expanded') === 'true'
  }

  async toggle(): Promise<void> {
    await this.locate('trigger').click()
  }
}
```

A harness that drives several components lists them all (`static component = ['sheet', 'dialog']`).
The base `Harness` drives any component. Keep the constructor's signature in subclasses, because
`@child`, `find()` and `findAll()` construct them. The example on the
[Introduction](/getting-started/introduction.md) page has a small harness.

| Member                     | What it is                                                                                     |
| -------------------------- | ---------------------------------------------------------------------------------------------- |
| `element`                  | The component's root, looked up on every read. Throws when it is not rendered                  |
| `exists`                   | Whether the component is rendered now                                                          |
| `part(name, value?)`       | One of the component's parts, or the one with that `data-test-jn-value`. Throws if none exists |
| `queryPart(name, value?)`  | The same, or `null`                                                                            |
| `parts(name)`              | All of the component's parts with that name, in document order                                 |
| `values(name)`             | The `data-test-jn-value` of each of those parts                                                |
| `child(Class, options?)`   | A child harness, created once and kept (what `@child` uses)                                    |
| `find(Class, options?)`    | A one-off child harness                                                                        |
| `findAll(Class, options?)` | A harness for every instance of `Class` inside this one                                        |
| `Class.findAll(options?)`  | A harness for every instance in the test                                                       |

`options` is a `@name`, or `{ name, index }`. A part belongs to the nearest component above it.
Thus, a component inside another component keeps its own parts. A component that wraps your
content (a `Scroller`, a layout, a `Heading`) marks its root `data-test-jn-wrapper`. Its harness
searches only inside that root. But a part inside the root belongs to the component around the
wrapper.

## Portals and the top layer

Some parts render outside their component's root. A dialog's content renders in the top layer,
and a popover portals its content to the end of `<body>`. Those parts carry
`data-test-jn-owner`, the `id` of the root that they belong to. The harnesses follow this
attribute, so they find `dialog.part('content')` and any child inside the content, wherever the
content renders.

Overlays close on Escape or on a press outside, through the dismiss stack. The stack listens for
`pointerdown`, as Radix's does. `click()` sends no pointer events, so use these helpers to drive
overlays:

| Helper                         | What it does                                                                          |
| ------------------------------ | ------------------------------------------------------------------------------------- |
| `press(element, options?)`     | Presses an element as a pointer does: `pointerdown`, then `click()`, then `pointerup` |
| `pressOutside(target?, opts?)` | `press()` outside every layer: on `target`, or the test's root element                |
| `pressEscape(target?)`         | Presses Escape where focus is, or on `target`. Only the top layer closes              |
| `isInTopLayer(element)`        | Whether it is an open popover or a modal `<dialog>`                                   |
| `placementOf(element)`         | `{ side, align }`, where an anchored element ended up                                 |
| `setupAnchorFallback(hooks)`   | Forces the Floating UI fallback for a module's tests, as CI's second run does         |
| `hover(element, options?)`     | Rests the pointer on an element, as a mouse does, and waits for the delay it sets off |
| `unhover(element, options?)`   | Moves the pointer off an element, and waits as `hover()` does                         |
| `sendPointer(target, type, …)` | One real `PointerEvent`, for drags (a Resizable handle, a Scroll Area thumb)          |
| `setupTranslator(hooks, t)`    | Registers a translator as `translator:main` for a module's tests                      |
| `pseudoTranslator`             | A pseudo-locale translator, `⟦Ćĺóśé⟧`, that shows a string that skipped translation   |

`{ pointerType: 'touch' }` presses as a finger does. A harness that drags takes distances in CSS
pixels, because the test container is scaled.

## Keyboard and focus

A test cannot press the real Tab key. `triggerKeyEvent(element, 'keydown', 'Tab')` sends the
event, but focus does not move. `tab()` does what the browser does:

```ts
import { pressKey, tab, tabOrder, typeKeys } from '@ember-joinery/test-support'

await tab() // to the next element in the tab order
await tab({ shift: true }) // to the previous one
tabOrder(form) // the elements Tab visits, in order
await pressKey('ArrowDown') // keydown and keyup on the focused element
await typeKeys('ba') // one key press per character, for typeahead
```

`tab()` follows a browser's rules. Positive tabindexes come first, then document order. Each
group of radio buttons has one stop. It skips hidden, inert and disabled elements. `pressKey` and
`typeKeys` send only key events. They do not type into inputs: `fillIn` and `typeIn` do that.

## Toasts, the colour scheme and routing

`setupToaster(hooks)` points `toast()` at each test's own Toaster, so a toast never reaches the
next test. `ToasterHarness` reads the toasts:

```ts
import { ButtonHarness, ToasterHarness, setupToaster } from '@ember-joinery/test-support'

module('saving', function (hooks) {
  setupRenderingTest(hooks)
  setupToaster(hooks)

  test('it says so', async function () {
    await render(<template><SaveButton /><Toaster /></template>)
    await new ButtonHarness().click()
    await new ToasterHarness().toast().read('title').should.equal('Saved')
  })
})
```

`setupColorScheme(hooks, { system: 'light' })` isolates the machine's colour scheme and the
saved choice. `system.setSystem('dark')` switches the emulated OS, and `system.stored` is the
saved value. The test of the [Dark mode](/getting-started/dark-mode.md) example uses it.
`setupRouting(owner, map)` gives a test its own routes. `getRouter(owner)` gives the router
service.

## Files, codes and observers

| Helper                              | What it does                                                               |
| ----------------------------------- | -------------------------------------------------------------------------- |
| `dropFiles(target, files)`          | Drops files on an element: `dragenter`, `dragover`, then `drop`            |
| `dragFilesOver(target, files)`      | Drags files over it, without dropping                                      |
| `dragFilesAway(target, files?)`     | Drags them away again                                                      |
| `fillOTP(code, within?)`            | Fills an `InputOTP` with a code, as ember-primitives' `fillOTP` does       |
| `scrollIntoView(target)`            | Scrolls an element into view as a user would, then waits for the observers |
| `waitForObservers()`                | Waits for what `viewport` and `onResize` report after a scroll or resize   |
| `findInShadow(root, selector)`, `…` | ember-primitives' shadow DOM helpers, for a `Shadowed`                     |

## Selectors

Every Joinery component renders these attributes. They are public API: the harnesses use them,
and you can also use them.

| Attribute                        | On                                                                                    |
| -------------------------------- | ------------------------------------------------------------------------------------- |
| `data-test-jn="<component>"`     | The root of each component instance: `dialog`, `button`, `select`…                    |
| `data-test-jn-name="<@name>"`    | The same root, when the component has a `@name`                                       |
| `data-test-jn-part="<part>"`     | Each part of a component: `trigger`, `content`, `item`, `option`…                     |
| `data-test-jn-owner="<root id>"` | A part rendered outside its root (in the top layer or a portal): the `id` of its root |
| `data-test-jn-value="<key>"`     | An option, item, tab or toggle, by its key                                            |
| `data-test-jn-wrapper`           | A root that wraps your content: the parts inside belong to the component around it    |

`selectors` builds CSS selectors for them and escapes the value. `attributes` has their names:

```ts
import { attributes, selectors } from '@ember-joinery/test-support'

selectors.component('dialog', 'edit-profile') // '[data-test-jn="dialog"][data-test-jn-name="edit-profile"]'
selectors.part('trigger') // '[data-test-jn-part="trigger"]'
selectors.value('apple') // '[data-test-jn-value="apple"]'
attributes.owner // 'data-test-jn-owner'
```

## The add-ons' harnesses

Each opt-in add-on has its harnesses at its own `/test-support`, so the core packages never
import an add-on:

| Package                         | Harnesses, from `<package>/test-support`                                                   |
| ------------------------------- | ------------------------------------------------------------------------------------------ |
| `@ember-joinery/chart`          | `ChartHarness`, `PolarChartHarness`, `ChartTooltipHarness`, `ChartLegendHarness`           |
| `@ember-joinery/carousel`       | `CarouselHarness`                                                                          |
| `@ember-joinery/data-table`     | `DataTableHarness`                                                                         |
| `@ember-joinery/code-block`     | `CodeBlockHarness`                                                                         |
| `@ember-joinery/file-upload`    | `FileUploadHarness`, `FileUploadItemHarness`                                               |
| `@ember-joinery/tiptap`         | `RichTextEditorHarness`                                                                    |
| `@ember-joinery/power-calendar` | `PowerCalendarHarness`, `DatePickerHarness`                                                |
| `@ember-joinery/maskito`        | `MaskedInputHarness`, `PhoneInputHarness`                                                  |
| `@ember-joinery/formwright`     | A field harness for each control, on [Formwright's `FieldHarness`](/formwright/testing.md) |
| `@ember-joinery/auth`           | `SignInFormHarness`, `UserMenuHarness`, `PasskeyListHarness`, `AuthCallbackHarness`        |
| `@ember-joinery/scene`          | `SceneHarness`                                                                             |

## Beyond Ember's test runner

Joinery's harnesses run under `@ember/test-helpers`. To drive the same pages from Playwright,
Cypress or jsdom with one harness class, see [harnessed](https://ember-workbench.dev/harnessed/).
