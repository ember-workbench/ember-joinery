# Contributing

> **1.0.0, in review.** Everything in [docs/prd/2026-11-11-joinery-plan/index.html](https://ember-workbench.dev/joinery/docs/prd/2026-11-11-joinery-plan/index.html) is built, and nothing is
> published yet; the plan's "Next steps" say what is left.

## Setup

```bash
pnpm install
pnpm build     # the test app, guide and examples import the packages' built output
pnpm start     # the demo (test-app); Vite prints its URL
```

pnpm runs scripts on Node 24 (`useNodeVersion` in `pnpm-workspace.yaml`).

The tests run in Chrome. Outside CI, testem uses the Playwright Chromium at
`/opt/pw-browsers/chromium` when there is one (cloud dev containers often have it), and
`CHROME_BIN` points it at any other Chrome or Chromium.

## The gate

CI runs exactly these; run them before opening a PR.

```bash
pnpm format:check
pnpm build
pnpm lint
pnpm typecheck
node --test scripts/*.test.mjs
pnpm test                          # test-app, Ember 7.3
pnpm --filter docs-app test        # every guide example and page
pnpm test:examples                 # vite-basic, classic, tailwind, formwright, one at a time
pnpm parity                        # screenshot comparison with shadcn/ui (see "Parity")
```

CI runs the guide's tests in 3 parts, each on its own runner. To run one part, set
`GUIDE_TEST_PART=1-3`. `pnpm test` runs the test app's suite in two pages at once.

CI also runs the suite on the previous LTS (6.12) by overriding `ember-source` for the whole
workspace. To do that locally, add `ember-source: ~6.12.0` directly under the top-level
`overrides:` key in `pnpm-workspace.yaml` (where CI's `sed` puts it), then run
`pnpm install --no-frozen-lockfile && pnpm build && pnpm test`, and revert both files afterwards.
Overriding only the test app loads two copies of Ember.

CI also runs the suite once more with CSS anchor positioning turned off, so the Floating UI
fallback is tested too. Locally that's `pnpm test:anchor-fallback`: it builds the test app with
`JOINERY_ANCHOR_FALLBACK=1`, which puts `globalThis.JOINERY_ANCHOR_FALLBACK = true` on the page
before any module runs. `@ember-joinery/primitives/anchor` reads that global each time it
anchors an element (not once at import), and uses Floating UI whenever it is `true`. A test
module can force the same with `setupAnchorFallback(hooks)` from `@ember-joinery/test-support`,
so tests that care can cover both ways in one run.

## Generated files

Files that every unit of work would otherwise touch are generated, so parallel changes never
collide. Don't edit them by hand.

- **Package barrels.** Each package's `src/index.ts` is written by `scripts/gen-barrels.mjs`
  from the modules present, every time the package builds or typechecks (`pnpm barrels` runs it
  alone). The barrels are gitignored. A package lists its barrel folders under
  `"joinery": { "barrels": [...] }` in its `package.json`; an add-on's `src/test-support` gets
  its own. A barrel re-exports every module's named exports, and a default export under the
  PascalCase of its file name (`button-group.gts` becomes `ButtonGroup`). That name can't spell
  an acronym (`input-otp.gts` gives `InputOtp`), so where upstream's name has one (`InputOTP`),
  export the component by that name instead of as the default. A folder with its own index
  (`anchor/index.ts`) counts as one module, and the files beside its index stay private. Names
  starting with `_`, and `-private` folders, stay out. Two modules exporting the same name fail
  the build.
- **The guide's page order.** Kolay orders a section's pages by its `meta.json` and fails the
  build if the list misses a page. The A–Z sections (Components, Primitives, Charts, Blocks,
  Formwright, Reference) get theirs from `scripts/gen-guide-meta.mjs`, which docs-app's Vite
  config runs on every build, test run and dev server start; those files are gitignored. A
  section's `index.md` is its overview and always comes first. Getting started, Accessibility
  and Internationalization, and the order of the sections themselves, are hand-written
  `meta.json` files: add a page to its section's `meta.json` where it belongs in the reading
  order.
- **Pages that moved.** A guide page keeps its old address: `MOVED` in
  `docs-app/app/routes/page.ts` sends it to the new one, since READMEs on npm link to it.
- **The copy CLI's registry.** `packages/cli/registry/` (the components' source and
  `manifest.json`, what each needs) is written from `packages/ember/src` by
  `packages/cli/lib/build-registry.mjs` when the CLI builds or packs; it is gitignored. A new
  component is copyable with `npx ember-joinery add` with nothing to edit, and its guide page
  shows the command under Installation, as every core page does. `test-app`'s `pnpm copy` adds
  every component to `test-app/app/joinery` (gitignored) before it typechecks and tests, so the
  copies are checked as app code.
- **The guide's page list.** The pages acceptance test builds its `PAGES` from
  `docs-app/app/templates`, so a new page is tested as soon as it exists.

## Packages and their build

The packages are v2 addons: `primitives` and `ember` build with `@embroider/addon-dev` and
rollup, `test-support` with `tsc`. Each one's `dist/` (and `declarations/`) is what the test app,
the guide and the examples import, so rebuild after changing a package. The build empties both
first, so a deleted module leaves nothing behind.

Every module in a rollup-built package's barrel is also a subpath export, one per feature
(`scripts/entrypoints.mjs` finds them with the barrel's rules). `src/visually-hidden.gts` is
`@ember-joinery/primitives/visually-hidden`; a folder feature, `src/anchor/index.ts`, builds to
`dist/anchor.js` and is `@ember-joinery/primitives/anchor`. Files beside a folder's index,
`-private` folders and `_` names are bundled into the modules that use them, not published on
their own; import them by relative path inside the package only. A file and a folder with the
same name (`anchor.ts` and `anchor/`) fail the build.

`@ember-joinery/ember` also builds its CSS: after every rollup build, `packages/ember/build-css.mjs`
compiles each style with the Tailwind v4 CLI, Nova into `dist/joinery.css` and the other seven
into `dist/styles/<style>.css`, and copies `dist/tokens.css` (the Neutral base colour),
`dist/themes/<colour>.css` and `dist/tailwind.css`. A style is `src/css/setup.css` (Tailwind's
theme, inlined, but for `font-sans` and `font-mono`, which read the page's `--font-sans` and
`--font-mono` first, as upstream's globals.css maps them; tw-animate-css, shadcn's own variants
and the token mapping, none of it emitted),
then, in `@layer joinery`, `src/css/base.css` (the radius scale, and the share of Tailwind's
preflight upstream's parts rely on, scoped to `[data-slot]`), the ported sheet, and every
component's own CSS (`src/components/**/*.css`, A–Z). The script writes that entry itself, so a
component's CSS file needs no list edited. Between the sheet and the components' CSS it puts the
`MERGED` rules (listed in the script): where upstream gives one element two semantic classes
and its tailwind-merge lets the earlier rule's utilities beat the later's (a Navigation Menu
link with `navigationMenuTriggerStyle()` takes the trigger's padding), the winning class's rule
from that style's sheet is repeated for an element with both. Everything it ships is in that layer, but for what
Tailwind emits for the rules to use (`@property` registrations, keyframes, `@layer
properties`): the build fails on any other unlayered rule, which would beat an app's own
layered CSS (it drops the one shadcn's `tailwind.css` keeps for a bare `.shimmer` class). In
watch mode (`pnpm start` in the package), editing any CSS file under `src/` rebuilds them.

An add-on (`packages/code-block`, `packages/carousel`, `packages/chart`, `packages/file-upload`,
`packages/data-table`, `packages/tiptap`, `packages/power-calendar` and `packages/maskito`) is a
v2 addon like `ember`, built with the same rollup config, around the heavy dependency it wraps
(Shiki for Code Block, Embla for Carousel, d3's scales and shapes for Chart, ember-file-upload for
File Upload, Lattice's `@ember-lattice/core` and `@ember-lattice/ember` for Data Table, Tiptap for Rich Text Editor,
ember-power-calendar for Power Calendar, Maskito and libphonenumber-js for Masked Input and Phone
Input). Its harnesses are in `src/test-support/`, a barrel of their own and its
`/test-support` subpath (`"barrels": ["src", "src/test-support"]`), and it takes
`@ember-joinery/ember` and `@ember-joinery/test-support` as peers. It ships no CSS: upstream's
style sheets, which `ember` ports whole, already style its parts, so its inline utilities go in
`packages/ember/src/components/<name>.css` like any component's, and `joinery.css` styles the
add-on with nothing more to import. An add-on on one of Formwright's libraries (File Upload, on
ember-file-upload; Rich Text Editor, on Tiptap; Power Calendar, on ember-power-calendar; Masked
Input and Phone Input, on Maskito) has no upstream counterpart: its parts borrow the nearest
shadcn components' classes (Masked Input and Phone Input borrow Input's, Input Group's and
Select's), or render those components (the Rich Text Editor's Input Group, Toggle Groups and
Dropdown Menu; Power Calendar draws shadcn's Calendar, and its rules are calendar.tsx's inline
utilities), and its own rules go in that file all the same (`file-upload.css`,
`rich-text-editor.css`, `power-calendar.css`, `phone-input.css`). Nothing in the core packages
imports an add-on or lists its library.

`packages/formwright` is built the same way, around Formwright instead of a library of its own.
`@ember-formwright/ember` is a peer, not a dependency, as `@ember-joinery/ember` is: Formwright
keeps its controls and layouts in one registry, which the app and the package must share. Its
harnesses extend `@ember-formwright/test-support`'s, an optional peer. Its controls render
Joinery's components, and its layout draws shadcn's Field with Field's own part modifiers. What
Formwright's wrappers (`div.fw-field`, `div.fw-control-area`) need, `display: contents` and the
Field's rules restated one wrapper down, is in `packages/ember/src/components/formwright.css`,
and `scripts/formwright-css.test.mjs` holds it to `field.css`.

## Porting a component

Joinery copies [ui.shadcn.com](https://ui.shadcn.com/). Port from the upstream source at the
commits pinned in `upstream.json`, never from memory. `node scripts/upstream.mjs fetch` checks
both repositories out at those commits into `.upstream/` (sparse and shallow, so it's quick), and
`upstream/inventory.json` lists each docs page's examples and the style each is shown in.

1. Read, in `.upstream/shadcn-ui`:
   - the component's source, `apps/v4/registry/bases/radix/ui/<name>.tsx`;
   - its rules in each style sheet, `apps/v4/registry/styles/style-*.css` (Nova is the default);
   - its docs page, `apps/v4/content/docs/components/radix/<name>.mdx`;
   - every example that page references (`<ComponentPreview name="…">`), in
     `apps/v4/examples/radix/` (or `examples/base/` where the page's `styleName` is `base-*`,
     as on Combobox).

   If ember-primitives has the component, read it in
   `.upstream/ember-primitives/ember-primitives/src/components/` too. To see an example as
   upstream renders it, run the parity app (`parity/README.md`).

2. Put the behaviour in `@ember-joinery/primitives`, the styled component in
   `@ember-joinery/ember`, and the harness in `@ember-joinery/test-support`. Build the
   behaviour from the primitives' foundations: `controllable()` for state the caller may
   control (`@open`, `@defaultOpen`, `@onOpenChange`), `idFor()` for the ids ARIA ties
   together, `part()` and `As` for each part a caller may render as their own element (`@as`,
   `<LinkTo {{d.trigger}}>`), `Presence` for a part that animates out, and `getDirection()`
   wherever the text direction matters. The guide's Primitives section shows each.
   For focus: `{{focusScope}}` (or `createFocusScope()`) for a part that takes focus in, can
   trap it and gives it back, `RovingFocus` for items the arrow keys move between, `Typeahead`
   and `getNextMatch()` for typing to an item, and `focusable` and `{{restoreFocus}}` for
   finding focus a place. Test them with `tab()`, `pressKey()` and `typeKeys()` from
   `@ember-joinery/test-support`: a test can't press the real Tab key.
   For overlays: `{{topLayer}}` for a part that shows above everything, `{{anchorTo}}` (or
   `FloatingUI`) to place it against its trigger, `{{dismissable}}` to close it on Escape or a
   press or focus outside (with its trigger in `inside`), and `Portal` only where a part must
   render somewhere else. Test them with `press()`, `pressOutside()` and `pressEscape()`:
   `click()` sends no `pointerdown`, which the dismiss stack listens for. For a drag (a
   Resizable handle, a Scroll Area thumb), `sendPointer()` sends real `PointerEvent`s, which
   `triggerEvent()` doesn't; a harness that drags takes distances in CSS pixels, since the test
   container's scale makes the pointer's pixels differ. A modal part also
   makes the rest of the page inert (`inertOthers()`) and locks its scroll (`{{scrollLock}}`);
   a part that is a dialog (a Drawer, Command's dialog) builds on
   `@ember-joinery/primitives/dialog`, which does all of this.
   For a native control (`<input>`, `<textarea>`, `<select>`): `{{nativeValue}}`, which gives
   it `@value`, `@defaultValue` and `@onValueChange`, as Input, Textarea and Native Select have.
3. Its styles come from the ported style sheets, `packages/ember/src/styles/<style>.css`, which
   `node scripts/port-styles.mjs` writes from upstream's (it renames `cn-` to `jn-`, drops the
   `.style-<name>` wrapper, puts each selector in `:where()`, and makes physical sides logical,
   `pl-2` to `ps-2`, as upstream's right-to-left build does, so one sheet serves both
   directions; don't edit them by hand). The same script writes the base colours,
   `packages/ember/src/themes/<colour>.css`, from upstream's `registry/themes.ts`. Upstream also
   writes utility classes inline in the component. For those, run
   `node scripts/extract-classes.mjs <name> --out packages/ember/src/components/<name>.css`: it
   writes them as `@apply` rules, which the build puts after the style sheet's rules. Keep its
   output whole, because the order is upstream's. A class Tailwind has no utility for
   (navigation-menu's `origin-top-center`) styles nothing on ui.shadcn.com and would fail
   `@apply`, so the script asks Tailwind, set up as the build is, and leaves each such class out
   under a `NOTE`. Upstream's
   registry build (shadcn's `transformStyle`) swaps each semantic class for its style rule's
   utilities, and of two conflicting classes the later wins. Where the rule's utilities land
   depends on the call:
   - In a `cva()`, each string is swapped in place (its rule, then its inline utilities), and the
     strings run base, then variants. So an inline utility beats its own class's rule but loses
     to a later variant's: Badge's inline `focus-visible:ring-ring/50` loses to the ring colour
     in `jn-badge-variant-destructive`. The script checks each inline utility against the later
     strings' rules in all eight sheets. When a later class overrides it, the script moves it to
     a rule that skips that class (`:where(.jn-badge:not(.jn-badge-variant-destructive))`), and a
     `NOTE` marks any case this can't express.
   - A `cn()` call gathers the semantic classes of all its plain string arguments and puts their
     rules at the front of the call, so every inline utility in it beats all of them, a later
     argument's included. Where the first argument isn't a plain string
     (`cn(buttonVariants(…), "cn-x …")`), the rules go ahead of it too, and a `NOTE` says so.
   - Some semantic classes are never swapped, so ui.shadcn.com never styles them: those behind a
     condition (`open && "cn-x"`), in a `cn()` call that isn't a `className` (Calendar's
     `classNames={{…}}`, Input OTP's `containerClassName`), and in a cva compound variant. A
     `NOTE` marks each one; to match upstream, keep that class off the element. A
     `<part>ClassName` prop's rule goes on `jn-<data-slot>-<part>` instead
     (`jn-input-otp-container`), the class to give that element. Calendar's `classNames` parts
     have no slot at all: their utilities go in `calendar-parts.css`, on react-day-picker's own
     `rdp-<part>` classes, which Joinery's Calendar renders where DayPicker does.

   - transformStyle keeps five semantic classes on the element for its other transforms
     (`cn-rtl-flip`, `cn-font-heading`…), and other parts share them, so a rule never has one as
     its subject on its own. An element whose only semantic classes are kept ones (a
     sub-trigger's chevron, `cn-rtl-flip ml-auto`) gets its rule inside the nearest enclosing
     element with a class of its own (`:where(.jn-dropdown-menu-sub-trigger) > :where(.jn-rtl-flip)`),
     so it moves no Breadcrumb separator or Pagination arrow.

   The output also lists the `group/*` markers the element must keep, and leaves conditional
   classes as comments.

   A rule written by hand that has to restate a style sheet's per-style utilities, for an
   element the sheet's selector can't reach, puts each style's under its `style-<name>`
   variant (after upstream's `.style-<name>` wrapper), which `build-css.mjs` declares in every
   style's compile and which matches only in that style's: `@variant style-nova { @apply
rounded-md; }`. Trace's rule for a trigger inside an overlay's root is one, with a test in
   `scripts/build-css.test.mjs` that holds the copy to the sheets, and Input Group's margin for a
   button in an addon's overlay root another, with one in `scripts/input-group-css.test.mjs`
   (see "Through an overlay's root" below). So is a sheet's responsive utility that an inline one
   would otherwise beat: upstream's Tailwind emits `sm:min-h-8` after `min-h-11`, but here the
   sheet comes first and a media query adds no weight, so Questionnaire's action row restates
   each sheet's `sm:min-h-*` after its inline rule.

   The script reads one file, so where a part renders another upstream component
   (ItemSeparator and ButtonGroupSeparator render Separator), that component's inline
   utilities go after the output by hand, under a comment that says so. They come first in its
   `cn()` call, so the part's own classes beat them: leave out each one the part's rule or
   inline utilities override in any style (ButtonGroupSeparator's `bg-input` beats Separator's
   `bg-border`), since after the sheet it would win instead. Its ARIA comes from that
   component's primitive (the parts spread `separatorAria()` from
   `@ember-joinery/primitives/separator`), but the part doesn't render the styled component:
   component CSS goes in A–Z, so `separator.css`, after `item.css`, would beat the part's rules.

A component is done when it has everything listed under "Definition of done for every
component" in the plan: its primitive, the styled component, its harness, tests written with the
harness (including the keyboard pattern, controlled and uncontrolled state, RTL and an axe audit),
a guide page with every upstream example, a parity mapping for each example, and a changeset.

### The pattern, with Button as the reference

Button was ported first so every later component can copy it. A component `<name>` is these
files, each its own, so components land side by side without touching each other's:

| File                                                    | What it holds                                 |
| ------------------------------------------------------- | --------------------------------------------- |
| `packages/ember/src/components/<name>.gts`              | The component (the barrel exports it)         |
| `packages/ember/src/components/<name>.css`              | `extract-classes.mjs`'s output, kept whole    |
| `packages/test-support/src/<name>.ts`                   | Its harness, `<Name>Harness`                  |
| `test-app/tests/integration/components/<name>-test.gts` | Its tests, written with the harness           |
| `docs-app/app/templates/components/<name>.md`           | Its guide page                                |
| `docs-app/app/examples/<example>.gts`                   | One per upstream example, named as upstream's |
| `docs-app/tests/examples/<example>-test.gts`            | Each example's test                           |
| `parity/map/<name>.json`                                | Each upstream example, mapped                 |
| `.changeset/<name>.md`                                  | Its changeset                                 |

**The markup.** Each part renders what upstream's does, plus Joinery's test attributes:

- the classes upstream's source gives it: its semantic classes renamed (`jn-button
jn-button-variant-outline jn-button-size-sm`) and the markers `extract-classes.mjs` lists
  (`group/button`). A part upstream gives no semantic class gets `jn-<data-slot>`, the class
  the script's rules use (`jn-spinner`). An icon upstream sizes with a class (Spinner's
  `size-4`) keeps the marker the script names for it (`jn-size-4`): no rule styles it, but the
  style sheets' `svg:not([class*='size-'])` rules look for a `size-` class to leave an icon
  with its own size alone, as they do upstream's;
- `data-slot`, and Radix's `data-state` (`open`, `checked`…), as upstream's;
- typed `@variant` and `@size` arguments, rendered as `data-variant` and `data-size`, with
  upstream's defaults;
- `data-test-jn="<name>"` and `data-test-jn-name={{@name}}` on the root, and
  `data-test-jn-part` on each other part.

Render them in the template (so a server-rendered page is styled), with `...attributes` last,
so a caller's `class` adds to the component's and their attributes win.

**A part that floats.** A part placed against its trigger (a popover, a tooltip, a menu, a
select's list) takes Radix's Popper arguments with Radix's defaults, through
`packages/primitives/src/-private/popper.gts` (imported by relative path), as Popover, Tooltip
and Hover Card do: `popperOptions()` and `anchorContent` anchor it, `exposeProperties()` sets
the `--radix-<name>-content-transform-origin` (and the rest) that upstream's classes read,
`PopperArrow` is Radix's arrow, `Delay` is an open or close delay that `settled()` waits for,
and `graceArea()` is the path a pointer may cross to the content. In the top layer the content
is a popover, whose `overflow: auto` would clip an arrow: `src/css/base.css` resets the
browser's popover styles on every part (`[data-slot][popover]`), that one included, so test the
computed `overflow` rather than adding a rule. Two template traps: where a file imports
ember-modifier's `modifier`, `(modifier …)` in its templates means that function, not the
keyword (import it as `functionModifier`); and a curried `(modifier …)` is a new modifier
whenever its arguments change, so give one that keeps state (a focus scope) an `enabled`
argument rather than currying it in an `(if …)`. A part whose size follows its trigger's (a
select's list, `min-w-(--radix-select-trigger-width)`) calls `ignoreROError()` from
`resize-observer.ts`: anchoring sets that width from a resize observer, and the browser's benign
"ResizeObserver loop" message would otherwise fail the test.

**Through an overlay's root.** Radix's overlay roots (Popover, Tooltip, Dialog, Select, the
menus) and Base UI's Combobox render no element, so upstream's trigger is its parent's child, and a rule upstream
writes for that child (a Field's `*:w-full`, an Input Group addon's `has-[>button]` margin)
reaches it. Joinery's root is an element with `display: contents` (its `data-test-jn` names
it), which such a rule reaches instead, so restate the rule one root down, by hand, at its
weight: `select.css` does for a Field's, `trace.css` for a trigger around a Trace's line,
`input-group.css` for an addon's, and `button-group.css` for a group's parts (a dropdown's,
popover's, select's or tooltip's trigger, or a combobox's input, as a part), each style's utilities under its
`style-<name>` variant (see "Porting a component", step 3), with a test that holds the copy to
the sheets.

**Your own element.** Every part takes `@as`, a tag (`<Button @as="a" href="/login">`), through
`As`. For a component of the caller's own, such as `LinkTo`, there is a part modifier made with
`part()`: a compound component yields one per part (`<LinkTo {{d.trigger}}>`), and a component
that is one part exports one, named `as<Name>` (`<LinkTo {{asButton variant="outline"}}>`).
Never name it after the component in lower case: a binding named `button` (or `input`, `label`,
`table`…) turns every `<button>` in the importing file's templates into a call to it. The
modifier and the template take their classes and attributes from the same functions
(`buttonClasses`, `buttonAttributes`), so both render the same thing, and a test checks it.

**Parts.** A compound component yields its parts in one object, each as a component and as its
modifier: Card yields `Header`, `Title`… and `header`, `title`… (`<c.Title @as="h3">`,
`<LinkTo {{c.title}}>`). A part with nothing of its own to track, which always renders the same
classes, `data-slot` and `data-test-jn-part`, comes from `staticPart()` and
`staticPartModifier()` in `packages/ember/src/-private/static-part.gts`, both made from the
one spec, as Alert's, Card's and Empty's are; a part that takes arguments, such as Empty's
`Media` (`@variant`), has its own template and `part()`, from shared functions as Button's.

**Icons and strings.** Upstream's `lucide-react` icons are `lucide`'s, drawn by `<Icon>`
(`ArrowUpIcon` is `<Icon @icon={{ArrowUp}} />`). An icon a component draws itself can be
replaced, and every string it shows is an argument with upstream's English as the default
(Spinner's `@label`, `Loading`). That default is a `Message` in the package's `src/messages.ts`
(`joinery.<component>.<name>`), shown through `translate(this, messages.x)` or `{{t messages.x}}`
from `@ember-joinery/primitives/i18n`, so an app's translator words it; a string made of parts
(`Value 2 of 3`) is one message with placeholders. Its pseudo-locale test, with
`setupTranslator(hooks, pseudoTranslator)`, checks that each one is wrapped. An icon upstream marks `cn-rtl-flip` (a breadcrumb's chevron,
pagination's arrows) keeps `jn-rtl-flip`, which `src/css/base.css` mirrors right to left, as
upstream's right-to-left build does.

**Parts with a tag of their own.** A part with nothing of its own to track whose element isn't
a `div` (a table's `tr`, a breadcrumb's `ol`) comes from `taggedPart()` and
`taggedPartModifier()` in `packages/ember/src/-private/tagged-part.gts`, both made from one spec
of its tag, classes, `data-slot`, `data-test-jn-part` and any ARIA upstream gives it, as
Table's, Breadcrumb's and Pagination's are.

**Controls in a form.** A control that is a button, as Radix's Checkbox, Switch and radios are,
takes part in a native form as Radix's does, through a hidden native input beside it (Radix's
"bubble input"): `FormControl` and `BubbleInput` in
`packages/primitives/src/-private/form-control.ts` (imported by relative path) find the
control's form once it has rendered, repeat its `name`, `value` and `form` attributes on the
input, keep the input checked with it, and fire `input` and `change` at the form. As on a native
input, the form field's name is the `name` attribute and `@name` stays the harness's; where the
root can't take a `name` (a radio group's `<div>`), it is an argument, `@formName`. In a test of
one, call the form element anything but `form`: a local by that name turns the template's
`<form>` into a call to it. A Questionnaire item is the exception to `@name`: an item is a part
of its questionnaire, so its `@name` is its answers' form name and the item's name in `@items`,
and the harness finds it by that (`data-test-jn-value`).

**The harness** extends `Harness`, names `static component`, reads state through the DOM and
ARIA (`label`, `isDisabled`, `isPressed`), and acts with `@ember/test-helpers` (`click()`,
`focus()`). The guide page's Testing section lists its members.

**The tests** cover rendering (classes and data attributes), every variant and size, the style
sheet actually styling it (computed sizes, so a missing rule fails), attributes and listeners,
controlled and uncontrolled state where it has any, the APG keyboard pattern and focus, `@as`
and the modifier, RTL (in a `DirectionProvider`, checking that logical sides flip), and the
harness's own members. Every test ends in `a11yAudit()`.

**Upstream's colours and AA.** Where upstream's own colours fall short of WCAG AA's 4.5:1 for
small text in its light themes (the destructive Badge, `--destructive` on its own tint), Joinery
keeps them: the component's page says so in its Accessibility notes, with the CSS that meets AA,
and the audits leave out only those elements
(`a11yAudit({ include: [['#ember-testing-container']], exclude: [[selector]] })` in a test that
needs it, and a file in `docs-app/tests/acceptance/upstream-contrast/` for the guide's pages
test), so everything around them is still checked. Better still, leave them out of the
colour-contrast rule alone, as Avatar's tests and the pages test do: one audit with
`color-contrast` turned off, then one that runs only it (`runOnly: ['color-contrast']`) with
those elements excluded, so every other rule still runs on them. There is one exception: a
destructive Alert's description. Upstream gives it 90% of `--destructive` (4.49:1). A rule by
hand at the end of `alert.css` gives it the full colour. The plan's Summary records this
deviation from upstream.

**The guide page** follows its ui.shadcn.com page: the title and description, the first example,
Installation, Usage, then each of upstream's sections in upstream's order, with its `<Example>`
and upstream's text (in Joinery's terms: `@variant` for `variant`), then API Reference
(arguments, the modifier, data attributes), Keyboard interactions, Accessibility, Testing and
Upstream (the link and the pinned commit).

**The examples** are upstream's, line for line: the same text, the same layout classes (the
guide compiles Tailwind's utilities for them, see "The guide") and the same icons. Where one has
to differ, a comment in it says why: an icon-only button upstream leaves unnamed gets
`aria-label`, so the audit passes, and an icon from another set is lucide's. An example that
needs a component that hasn't landed waits for it, and the gap is listed in the PR.

**Waiting examples.** A waiting example keeps its section on the page, with upstream's text
and a line saying what it comes with, and stays out of the parity map (so
`--require-complete` still counts it). The page's map names it, and what it waits for, in its
`$comment`. When you land a component, look for its name there (`grep -l 'Badge'
parity/map/*.json`), port the examples that waited for it onto their pages, map them, and take
them out of the `$comment`. So Button's page waited for Dropdown Menu (and for an overlay to join a
group): its `button-group-demo` (mapped on Button Group's page) went back in Button's Button Group
section once both had landed. At 1.0 nothing waits: every component page's example is ported and
mapped. (The forms pages' examples are ported but not mapped, since the parity reference app
doesn't render them; see the plan's forms deviation.)

**The parity map** lists every example on the page. One shown on two pages
(`button-group-demo` is on Button's and Button Group's) is mapped on the page the inventory
names as its `page`.

## Tests first

Behaviour changes start with a failing test in `test-app/tests/`. Write tests with harness
classes, not raw selectors. A new component gets a harness class; page objects are harness
subclasses with `@child` declarations. Every test ends in an axe audit.

A part that opens on hover (a tooltip, a hover card) is tested with `hover()` and `unhover()`
from `@ember-joinery/test-support`, which move the pointer as a mouse does (`click()` sends no
pointer events); its delays hold `settled()`, so a test waits them out.

A component's harness extends `Harness` from `@ember-joinery/test-support`: it names its
`data-test-jn` value in `static component`, reaches its parts with `part()`, and reads state
through ARIA. The package's README covers the base class and the `data-test-jn-*` selector
reference, and `test-app/tests/fixtures/harness/` has small examples. A component that wraps
the caller's content (a `Scroller`, a layout, a `Heading`) marks its root
`data-test-jn-wrapper`, so the parts inside stay the component's around it, and styles its own
elements by `data-jn-*` attributes rather than `data-slot`, because joinery.css resets every
`[data-slot]` and all it holds.

## Parity

`pnpm parity` renders each mapped upstream example in the React reference app (`parity/`) and
the matching Ember example in the guide's `/parity/<name>` route, then compares screenshots in
light and dark: the same fixed viewport, fonts and Chromium on both sides, with animations off.
Each page's images have loaded (or failed) first, both those in the page and those an avatar
loads off it (`new Image()`, as Radix's and Joinery's do) before it swaps out its fallback, so
both sides show the same state. While a screenshot is taken, both pages' `resize` and media
query `change` listeners are held back: to capture a page taller than the viewport, Chromium
resizes the window and back, and on a busy page it can draw a frame with the window a pixel
wide, which a page that listens takes for a phone (dashboard-01's sidebar and chart would). The diff is measured over the content's bounding box, the smallest box holding everything on
either page that isn't the background (the whole page, if the two backgrounds differ), so an
empty stage or a missing part fails however small the example is. Two pixels count as different
when they are more than about 8 levels of grey apart, so a 1px `--border` line or a `--muted`
fill registers; pixelmatch still leaves anti-aliased edges out. A diff over the threshold (1% of
the box's pixels) fails, unless the map gives that example its own threshold (one for both
themes, or one for each) along with a written reason, or compares only a `region` of it (a
CSS selector, such as the chart inside a charts gallery card). An example that changes on a timer
of its own (`progress-demo`'s bar moves half a second after it renders) gets a `wait` in the
map, which holds both screenshots back past it. Both pages showing nothing but
the background is an error. The report, with the compared areas and their diff side by side, is
written to `parity-report/index.html` (CI uploads it from `parity.yml`, one for each part).

Several comparisons run at once: one for each core, to 4, or as many as `--workers` says. CI
compares the examples in 4 parts on 4 runners, each with `--shard 1/4` and so on. To change the number
of parts, change `matrix.shard` and both uses of 4 in `parity.yml`.

`parity/map/<component>.json`, one file per docs page, maps upstream example ids to Joinery
examples (the format is in `parity/map/README.md`). With `--require-complete`, an upstream example
missing from the map fails the check too, and CI's `parity.yml` runs with it. With
nothing mapped, `pnpm parity` has nothing to compare and passes. To compare locally:

```bash
node scripts/upstream.mjs fetch
pnpm --dir parity install
pnpm exec playwright-core install chromium   # unless PLAYWRIGHT_BROWSERS_PATH already has it
pnpm build && pnpm guide:build
pnpm parity --only button          # components or upstream example ids; all mapped by default
```

The comparison runs playwright-core's own Chromium build, as CI does. `PARITY_CHROMIUM` points it
at another Chromium binary, but that one's screenshots won't match CI's, so use it to look, not to
set thresholds. `parity/README.md` has the details, including the fonts and why the stages leave
out the docs pages' preview classes.

## Upstream sync

`node scripts/upstream.mjs changes` lists what changed upstream since the commits in
`upstream.json` (ui sources, style rules, examples, docs pages, charts, blocks, the `docs/forms`
pages and their `form-*` examples, and ember-primitives' `src`), mapped to Joinery components
(the forms to `forms`, the guide's Formwright Forms page), plus any new upstream components.
ember-primitives' modules map to Joinery's through `EMBER_PRIMITIVES` in the script, so add a
module there when Joinery covers a new one. A weekly workflow (`upstream.yml`) keeps a tracking
issue up to date with it. When the report is longer than an issue can hold, the issue gets the
first part and links to the run's summary, which has all of it. A sync PR ports the changes and
moves `upstream.json` forward in the same PR, then reruns `node scripts/upstream.mjs inventory`
and `node scripts/port-styles.mjs`. Nothing else changes `upstream.json`; CI checks that the
inventory and the ported style sheets match it.

## Changesets

Every change to a published package needs a changeset (`pnpm changeset`). The packages version
together.

## Releasing

A release is cut by pushing a tag. Nothing publishes on a push or a merge: `release.yml`
publishes only from a pushed `v*` tag. `scripts/release-kit.test.mjs`, in the gate, checks that
no other workflow publishes.

1. PRs that change a published package carry a changeset (`pnpm changeset`). While any are
   pending on `main`, CI keeps a "chore: version packages" PR open, on the branch
   `changeset-release/main`, with the next version and the changelogs.
2. Merge that PR.
3. Tag the merge commit with the new version and push the tag:

   ```bash
   git switch main && git pull
   git tag -a v1.0.0 -m v1.0.0
   git push origin v1.0.0
   ```

`release.yml` checks that the tag is on `main` and matches every public package's version. Then
it builds the packages and publishes whatever is not already on npm through
`scripts/release-kit/publish.mjs` (OIDC trusted publishing with provenance; an optional `NPM_TOKEN` secret publishes a package that has no trust setting yet), and the job creates the GitHub release. If a run fails, re-run it: it skips what is
already published. The script replaces `changeset publish`, which hands the publish to pnpm, and
pnpm supports neither OIDC nor provenance; its header explains.
`node scripts/release-kit/publish.mjs --dry-run` packs and checks every package without
publishing anything (it asks the registry what is already there, so it needs the network).

`release.yml` and `scripts/release-kit/` come from the Ember Workbench release kit. Do not edit
them. Change `release-kit.json`, then run `node scripts/release-kit/release-kit.mjs`. The test
`scripts/release-kit.test.mjs` fails when they are not current. `scripts/release-kit/README.md`
has the details.

Every tarball carries the root's `LICENSE.md` and `NOTICE` (the notices of shadcn/ui,
ember-primitives, sonner, recharts and the rest of what Joinery ports): each package lists both in
its `files`, and its `prepack` copies them in from the root (`scripts/legal-files.mjs`), so the
root files are the only ones to edit and the copies are gitignored. `release-kit.json` names both
files in `npm.legalFiles`, so the publish script refuses a tarball without them.
`scripts/legal-files.test.mjs` fails for a package that does not list and copy both, so give a new
package the same `files` and `prepack`.

**A new package** cannot publish through OIDC until its name is on npm: npm sets a trusted
publisher only for a name that exists. Before the version PR that adds the package merges, claim
the name from your laptop with `node scripts/release-kit/claim.mjs <name> --yes`. It publishes a
deprecated 0.0.0 stub with 2FA, and sets `ember-workbench/ember-joinery` / `release.yml` as the trusted
publisher. The tag release then publishes the first real version through OIDC.

The version PR is opened by a GitHub App, not `GITHUB_TOKEN`: GitHub runs no workflows for
pushes made with `GITHUB_TOKEN`, so the PR would never get its required checks. One App can serve
every repository that uses this workflow, Formwright's included. To set it up:

1. Create a GitHub App (Settings → Developer settings → GitHub Apps → New) with webhooks off and
   repository permissions **Contents: read and write** and **Pull requests: read and write**, or
   reuse the one you have.
2. Install it on this repository.
3. Generate a private key, then in this repository (Settings → Secrets and variables → Actions)
   add the variable `RELEASE_APP_CLIENT_ID` (the App's client ID) and the secret
   `RELEASE_APP_PRIVATE_KEY` (the whole `.pem` file).

Until both are set, the version job is skipped instead of failing, and you open the version PR
yourself, on the branch that the version job uses:

```bash
git switch -c changeset-release/main origin/main
pnpm changeset version
git add -A && git commit -m 'chore: version packages'
git push -u origin changeset-release/main
gh pr create --base main --title 'chore: version packages' --body 'Versions and changelogs.'
```

## The guide

`docs-app/` is the guide at `/joinery/guide/`, built with
[Kolay](https://github.com/universal-ember/kolay). `pnpm guide:start` serves it locally, and
`pnpm guide:build` builds it into `docs/site/guide/` (with `docs/site/404.html`, so deep links
load on GitHub Pages). Its tests run in the same Chrome as the test app's.

- There is one page per component, `docs-app/app/templates/components/<name>.md`, laid out like
  its ui.shadcn.com page. Primitives, charts, blocks and the Formwright bridge have sections of
  their own. The A–Z sections' `meta.json` files are generated (see "Generated files"), and
  `docs-app/tests/acceptance/pages-test.ts` renders every page and audits it with axe, so a new
  page needs no list edited. A page's examples may repeat a landmark, as upstream's do (every
  Breadcrumb is a nav called `breadcrumb`), so its `landmark-unique` check covers the guide's
  own landmarks and leaves the previews out; each example's own test audits it alone. A block
  preview (`@block={{true}}`) renders in a frame of its own, which axe doesn't enter from the
  page, so the pages test checks that it rendered and audits only the frame around it: its
  example's own test is what audits the block. The Blocks section's pages each show one of
  upstream's blocks (`registry/bases/radix/blocks`): its `page.tsx` is the example
  (`dashboard-01.gts`), and its components are files in a folder of the same name beside it
  (`dashboard-01/app-sidebar.gts`), which the Template tab shows after it, with every file
  they import in turn (`app-sidebar.gts`'s `./nav-main.gts`), so Copy takes the whole block;
  `docs-app/tests/unit/examples-test.ts` fails if a file in a block's folder isn't shown. A
  form in a frame that submits to nowhere is stopped there, and a link to a fragment
  (`href="#"`) moves within the frame, as on upstream's block pages, each a frame of its own
  address; neither loads the guide into the frame. Where a
  component keeps upstream's colours though they fall short of WCAG AA's contrast (see
  "Upstream's colours and AA"), it lists those elements, with the reason, in its own
  `docs-app/tests/acceptance/upstream-contrast/<component>.ts`: the pages test leaves them out
  of the colour-contrast rule only, and runs every other rule on them.
- Examples are `.gts` files in `docs-app/app/examples/`, one per upstream example, named
  `<component>-<example>`, each exporting the example as its default export. Show one in a page
  with `<Example @name="…" />` (add `@title`, `@align="start"` where upstream's preview aligns
  it, and `@fullWidth={{true}}` where upstream shows it full width: the chart demo's
  `[&_.preview>div]:w-full`, the charts gallery's interactive and tooltip charts; map those with
  `"fullWidth": true` too, so both parity stages widen them; `@block={{true}}` for a whole
  screen, which upstream previews as `type="block"` in an `<iframe>`, as the sidebar's: the
  preview renders in a frame 600px tall, so its fixed parts, `svh` heights and breakpoints are
  the frame's, and a component that measures its window (the Sidebar) measures the frame's; a
  Blocks page adds `@blockHeight`, the height ui.shadcn.com/blocks frames that block at, its
  registry entry's `meta.iframeHeight` or 930, so `@blockHeight={{1000}}` for dashboard-01).
  Where upstream's
  `<ComponentPreview>` sizes its preview (`previewClassName`) or lets it overflow its frame
  (`className="overflow-visible"`), as `upstream/inventory.json` records, pass the same:
  `@previewClass="h-96"` puts upstream's classes on the preview (add each class to
  `@source inline()` in `docs-app/app/styles/examples.css`, which compiles them), and
  `@overflow="visible"` stops the frame clipping a part that hangs below the example outside the
  top layer, as a navigation menu's viewport does. `docs-app/tests/unit/preview-classes-test.ts`
  checks both against the inventory; the parity stages leave them out. The frame has Preview, Template
  and Test tabs and a copy button. Above the preview, switchers show it in any of the eight
  styles, base colours and radii, light or dark, right to left, as glass (`data-jn-material="glass"` on the preview, for the materials), and in a 375, 768 or 1440px
  viewport (an `<iframe>` that wide, so the breakpoints respond). The guide loads every style,
  each scoped to the previews that pick it (`docs-app/joinery-css.mjs` builds that from the
  package's `dist/`, and what an app's sheet sets on `:root`, the radius scale, it sets on the
  preview), and the base colour and radius are tokens on the preview itself. A preview, like
  the parity route's stage, is rendered anew when its style changes: a browser doesn't restyle
  what's inside an `@scope` root when its `data-style` changes in place.
- An example lays itself out with upstream's Tailwind classes. `docs-app/app/styles/examples.css`
  compiles Tailwind's utilities from `docs-app/app/examples` only, with no preflight, into
  `@layer utilities` above Joinery's, so a class on a component overrides its style as on
  ui.shadcn.com. Typography's examples are the one exception: bare headings, paragraphs,
  lists and tables styled with nothing but utilities, which rely on preflight, as any Tailwind
  app gives it. examples.css gives those examples alone the share of preflight
  they need, keyed on the stage's `data-example` (the frame's) or `data-parity` (the parity
  route's), so every other example still shows Joinery as an app without Tailwind sees it.
- Upstream's right-to-left examples (`<name>-rtl`, whose `<ComponentPreview>` has
  `direction="rtl"`) are shown with `<Example @name="<name>-rtl" @dir="rtl" />`. `@dir` puts
  `dir` on the preview, as the parity route's `?dir=rtl` does, and Joinery's components take
  their direction from the nearest `dir`, so the example needs no provider of its own. Port
  the Arabic text: upstream's preview opens in Arabic (it also offers Hebrew and English, a
  picker the frame doesn't have).
- Every example has a test, `docs-app/tests/examples/<name>-test.gts`, written with harness
  classes and ending in an axe audit. A test renders its example in Nova, as a preview starts
  (the test helper puts `data-style="nova"` on the test's root). The guide shows it in the example's Test tab, so write it
  the way you'd want a reader to write theirs. `docs-app/tests/unit/examples-test.ts` fails
  when an example has no test, a test has no example, or a test never calls `a11yAudit()`.
- The guide's own CSS (`docs-app/app/styles/app.css`) sits in `@layer guide`, below
  `@layer joinery`, so Joinery's rules win wherever a component renders. The example's preview
  and the parity route are a `guide-stage`, and the guide's rules stop there: its prose and
  link rules are `@scope`d to stop at an example or a stage, its `box-sizing: border-box` reset covers the
  stage but not what's inside, and the text styles the page would pass down (font, size, line
  height, colour) start over, as in upstream's preview, with `--font-sans` and `--font-mono` set
  to Geist's, as ui.shadcn.com sets them, for a part that sets its own font (Kbd's keys). The
  stage adds no reset of its own, so the guide and the parity comparison see Joinery as an app
  without Tailwind does. That
  includes box sizing: upstream's parts get `border-box` from Tailwind's preflight, and
  joinery.css gives Joinery's parts the same (`src/css/base.css`, scoped to `[data-slot]`), so
  the parity comparison catches a part that misses it. Keep new guide rules inside the layer, and scope any that select bare elements or
  every element.
- The Theme Builder (`getting-started/theme-builder.md`, `docs-app/app/components/theme-builder.gts`)
  shows each component page's first `<Example>` (a block's left out), read from the pages
  themselves, so a new page shows there with nothing to list. Each demo is a stage of its own, as
  an example's preview is, in the style, base colour, radius and tokens picked, and renders as it
  nears the viewport. Its controls are Joinery's own components, in Nova on Neutral.
- The Reference section is generated: `docs-app/app/templates/reference/<package>.md` for each
  published package renders `<PackageReference @package="…">`, which lists the package's public
  modules from its type declarations, each opening to Kolay's `<APIDocs>` (a component's
  `<ComponentSignature>`: arguments, blocks, element) for everything it exports. Kolay's TypeDoc
  run writes `docs/<package>.json` for each package in `API_PACKAGES` (`docs-app/vite.config.mjs`),
  and `docs-app/api-docs.mjs` refines it for the renderer: module names made unique, a class's own
  members, accessors as properties, a signature's `Args` intersection merged, and a comment's
  indented examples fenced as code. `@ember-joinery/test-support` has one entry point, so
  `packages/test-support/typedoc.json` gives TypeDoc each harness file instead, by a path
  relative to `docs-app`, where Kolay runs. A new package needs its page and its line in
  `API_PACKAGES`: `scripts/api-docs.test.mjs` fails until it has both.
- `/parity/<name>` renders one example with no frame and no guide around it, centred as
  upstream's preview is, for the screenshot comparison. `?theme=dark` puts `.dark` on `<html>`
  and `?theme=light` (the default) puts `.light` there, until the route exits (the guide itself is
  dark: `docs-app/workbench-guide-css.mjs` puts the kit's `workbench-guide.css` in the guide's
  layer and keeps it out of the previews). Either also pins `color-scheme`, so the
  browser's or OS's preference can't change the page. `?dir=rtl` lays it out right to left,
  `?align=start|end` places it, `?fullWidth=true` stretches it across the stage, and `?style=`
  and `?base=` pick a style and a base colour (Nova and Neutral by default). The example's root
  carries `data-parity="<name>"`; an unknown name renders `data-parity-missing` instead.

## The website

`docs/site/` is hand-written HTML, not generated. Its look is the shared Workbench design:
`workbench-landing.css`, the header and the footer, which the footer kit writes
(`node scripts/workbench-footer/footer.mjs`). The live components in the Theming section use
Joinery's own CSS, as an app does.
`pnpm site:css` (`scripts/site-css.mjs`) copies `tokens.css`, `joinery.css`, the base colours
(`themes/`) and the other styles (`styles/`) from `packages/ember/dist` into `docs/site/joinery/`
(gitignored), where the page links them. `site.css` holds only what this site needs; it loads
before Joinery's CSS, so its defaults for the live components (`@layer site-base`) sit below
Joinery's layer and its classes, unlayered, above. The live components on the page are
Joinery's markup, written out as the components render it (`jn-` classes, `data-slot`, ARIA),
and `site.js` does in plain JavaScript what the components do in an app: the switches toggle,
the theme picker swaps the base colour's and the style's sheets and sets `--radius`, and its Dark
mode switch puts `.dark` on the box of the live components. The page itself is always dark.

The site's images are made from the real thing by `pnpm site:screenshots`
(`scripts/site-screenshots.mjs`, after `pnpm build && pnpm guide:build && pnpm site:css`; it
needs the network, for the fonts): the Components section's tiles, each a guide
example on the built guide's parity route (its `SHOTS` list names each one and the page its tile
links to), the guide's example frame, and `docs/site/social-card.png`, rendered from
the landing page. `--only card,social` retakes
some. `scripts/site.test.mjs`, in the gate, holds the page to the repository: each section's
heading links to itself, every local link and image resolves (a guide link to a page in
`docs-app/app/templates`), every `jn-` class and `data-slot` is one Joinery's sources render, the
theme picker offers every style and base colour the package ships and the guide's radii, the
Components section links every component page and shows every shot the script takes, and the
Install section names every published package. So a new component page or package fails it until
the site lists it.

The Shells section (`#shells`) frames one of the guide's shells live, and `docs/site/shells.html`,
the gallery, frames each one. A frame is the built guide's parity route with `?block=true`, which
gives the shell the whole page (`&material=glass` and `&theme=dark` as the page's controls ask;
`site.js` writes the address). `scripts/site.test.mjs` holds both to the guide: the section and
the gallery link and frame every page of the guide's Shells section that is a shell, and say how
many there are. So a new shell fails it until both list it.

The plans are skillsaw pages in `docs/prd/`, with the knowledge base `docs/index.html` (see
"Plans and decisions" in AGENTS.md). `pages.yml` writes them as one bundle into `docs/site/docs/`
(gitignored), with `skillsaw publish tree`. The knowledge base is at
https://ember-workbench.dev/joinery/docs/index.html, and an old page address opens the page in its
viewer. To see the bundle on your computer, run `npx @skillsaw/cli@0.6 publish tree --assets files --out docs/site/docs`.

The live demo is `test-app/app`, built into `docs/site/demo/` by `pnpm demo:build`, and
`pages.yml` copies Joinery's CSS in and builds the demo and the guide into `docs/site/`, then
deploys it from `main` (CI's `site` job runs the same builds on every PR, so a break shows before
the merge). The deploy needs the repository's Pages source set to "GitHub Actions" (Settings,
Pages), a repository setting only the maintainer can change. When a change touches anything the
site shows (packages, components, arguments, an API used in a snippet), update `docs/site/` in
the same PR.

The demo also shows each of the guide's shells, at `/shells/<name>`, in place of the dashboard:
the copies `scripts/copy-shells.mjs` writes (see "Stories"), so a new shell shows there with
nothing to list. A button in the corner of every screen, the demo's `ShellSwitcher`, lists them
by family and turns glass on for the demo's root.

The demo is the guide's dashboard block (`docs-app/app/examples/dashboard-01`), with its
settings block (`sidebar-13`) over it at `/settings`, copied into `test-app/app/components/demo`
as an app copies a block in. `scripts/demo-blocks.test.mjs` fails when a copy differs from the
guide's, but for the files the demo adapts to its routes, which it lists; change a block in the
guide, then copy it again. The dashboard's page (`dashboard-01.gts`) is the app's application
template, inside the demo's root and beside its outlet and Toaster: the same script checks that
the template imports what the page does (from the demo's folder), and that its `style` and its
`SidebarProvider` are the page's, but for the `@name` the demo gives the sidebar. The blocks lay themselves out with Tailwind's utilities, which
`test-app/app/styles/demo.css` compiles from the demo's files alone, scoped to its root
(`[data-jn-demo]`) and with Tailwind's theme as a reference, so the integration tests, which
render outside it, still see Joinery as an app without Tailwind does. The app's application
template is the demo, so an application test with routes of its own registers its own
`template:application`. `test-app/tests/application/demo-test.gts` drives the demo with
harnesses.

## Stories

Each component has a story in `test-app/app/stories/`, shown with
[Jig](https://ember-workbench.dev/jig/). `pnpm start` serves them at http://localhost:4200/jig/, and
`pnpm stories:build` builds them into `docs/site/stories/`, which Pages publishes. Each story is
also a test in `pnpm test` (`test-app/tests/stories-test.ts`): it must render with no error.

- A new component gets a story: `name: 'Joinery/<Name>'`, controls for its arguments, actions for
  its callbacks. Use inline styles, not Tailwind utilities: the stories page does not compile them.
- Each of the guide's shells has a story too, under `Shells/<family>`. Do not write one:
  `scripts/copy-shells.mjs` copies every shell from `docs-app/app/examples` into
  `test-app/app/shells` and writes its story into `test-app/app/stories/shells` (both
  gitignored) each time the test app builds, typechecks or tests. A shell lays itself out with
  Tailwind's utilities, so its story renders it in the demo's root (`[data-jn-demo]`), where
  `test-app/app/styles/demo.css` compiles them.
- Where a component keeps upstream's colours below AA (see `upstream-contrast/`), its story lists
  the same elements in `parameters.a11y.known`, with the reason.

## The example apps

`examples/` holds an app for each way Joinery is consumed: `ember-vite-basic` (Vite and
Embroider), `ember-classic` (classic ember-cli with ember-auto-import 2), `ember-tailwind`
(Vite with Tailwind CSS v4), `ember-formwright` (Vite, with Joinery's inputs as Formwright
controls), `ember-pwa` (an installable PWA with the phone shell) and `ember-electron` (the
desktop shell in an Electron window). Each asks for the published version ranges, which the
workspace overrides with the local packages, and each has a smoke test that
`pnpm test:examples` and CI run.

The Tailwind app declares `@layer theme, base, joinery, components, utilities;` before
importing Tailwind: Joinery's layer above `base`, so preflight's resets don't undo its rules,
and below `utilities`, so a class on a component overrides them. Its tests check both.

Each app imports `tokens.css` and `joinery.css`, and the Tailwind one `tailwind.css` too. The
first three render a Button with a lucide icon, which their smoke tests drive with `ButtonHarness`:
that proves a classic app consumes `.gts` v2 addon components. The Vite and classic apps also
render seven add-ons: a Code Block, highlighted, which proves an add-on and the Shiki it loads on
demand build in both, a Carousel, which their smoke tests move with `CarouselHarness`, so an
add-on with a dependency of its own (Embla) builds both ways too, a File Upload, which they
fill with `FileUploadHarness`, so an add-on on another v2 addon (ember-file-upload, with its
macros) does too, a data table, which they sort with `DataTableHarness` (an add-on on the
Lattice engine, a port of TanStack Table's core), a Rich Text Editor, which they
format with `RichTextEditorHarness`, so an add-on on Tiptap and ProseMirror does too, a
DatePicker, which they open and choose a day in with `DatePickerHarness`, so an add-on on a v2
addon whose app tree carries a service (ember-power-calendar) does too, and a Masked Input and a
Phone Input, which they type into with `MaskedInputHarness` and `PhoneInputHarness`, so an add-on
with several dependencies of its own (Maskito's packages and libphonenumber-js's metadata) does
too.

The Formwright app calls `setupJoineryForms()` from `app/app.js` and renders a Formwright form
of Joinery's Input, Select, Switch and Checkbox in a Card. Its smoke test describes the form
with Formwright's `FormHarness` and Joinery's field harnesses, declares it in a `CardHarness`
with `@form`, and submits it: so Formwright's registry, Joinery's controls and both packages'
harnesses build and work together in an app.

`ember-pwa` is the phone shell as an installable PWA: a manifest, a small service worker with
no library, and a fullscreen App Shell with a Tab Bar, a Navigation Stack on nested routes, a
Pull To Refresh and a "Reduce transparency" setting. Its smoke test drives the shell with the
harnesses, and it reads the built `index.html`, the manifest and the service worker. The app
registers the service worker in a production build only, so no test runs with one.

`ember-electron` is the desktop shell: a Window Frame with a Title Bar, a Split View, an
Inspector and a Status Bar. `app/platform.js` chooses CSS glass in a browser and native
vibrancy in Electron, and the smoke test runs the two branches in Chrome. `electron` is not a
dependency, because each install would download its binary: the `electron` scripts get a
pinned version with `pnpm dlx`. Its `test` script first runs `node --test` on
`electron/main.cjs` with a stub in place of Electron, which holds the window's security
options. No test starts Electron.
