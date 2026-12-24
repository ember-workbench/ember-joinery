# Internationalization

Joinery's own strings in your app's language.

A component shows a few strings of its own. Examples are a dialog's "Close", a calendar's "Go to the
Next Month" and a slider thumb's "Minimum". These strings are in English until your app registers a
translator. Then the translator gives them. Your app's i18n library can be that translator, through
msgid's adapters. The library can be gettext,
[ember-intl](https://ember-intl.github.io/ember-intl/), i18next, Lingui or one of your own.

<Example @name="i18n-translator" @title="A slider's thumbs, named by the app's translator (see the Test tab)." />

An argument still wins over the translator. `@closeLabel`, `@label`, `@labels`, `@getThumbLabel` and
similar arguments show the same text as before. With no translator and no argument, the strings stay
in English. Thus, an app that does not translate sees no change. For a right-to-left language, also
set the direction. See [RTL](/internationalization/rtl.md).

## A translator

A translator is an object with a `locale` and a `t` method. Joinery's components look it up as
`translator:main` on the app's owner:

```ts
import type { Message, Translator } from '@ember-joinery/primitives/i18n'

interface Translator {
  /** BCP 47 locale. Make it tracked, so a change of language re-renders. */
  readonly locale: string
  /** The translated, interpolated string; English when it has none. */
  t(message: Message, values?: Record<string, unknown>): string
}
```

Each string is a `Message`. It has a stable `id` (`joinery.calendar.nextMonth`) and the English
`message` (the gettext msgid), with `{name}` placeholders. Some messages also have a `plural`, a
`context` and a `description` for translators. Register the translator in an instance initializer:

```ts
// app/instance-initializers/translator.ts
import type ApplicationInstance from '@ember/application/instance'
import { translator } from '../translator'

export function initialize(owner: ApplicationInstance) {
  owner.register('translator:main', translator, { instantiate: false })
}

export default { initialize }
```

or ship it as a class in `app/translators/main.ts`. The resolver finds the class and makes it once,
with the owner, so `@service` works in it. Some components take a `@locale`, such as a calendar or a
combobox. When you do not give one, they use the translator's `locale`.

## msgid

[msgid](https://github.com/joegaudet/msgid) is the shared contract that Joinery follows. It is also
the quickest way to a translator. It has an adapter for gettext, FormatJS (and thus ember-intl),
i18next and Lingui. Each adapter is a function that returns a `Translator`. Joinery does not depend
on msgid. Your app installs it:

```sh
pnpm add msgid
```

Every adapter falls back to Joinery's English for a message that is not in its catalog. It does the
same for an empty string. Thus, you can translate one string at a time.

## gettext

gettext is the first-class format. Every package exports its messages as data, from
`<package>/messages`:

```ts
import { messages } from '@ember-joinery/ember/messages'

messages.dialogClose // { id: 'joinery.dialog.close', message: 'Close' }
```

msgid's CLI turns those modules into a `.pot` template for translators. It also turns their `.po`
files into the catalog that `msgid/gettext` loads:

```sh
msgid pot @ember-joinery/ember/messages @ember-joinery/primitives/messages > joinery.pot
msginit -i joinery.pot -l fr -o fr.po   # or Poedit, Weblate, Crowdin…
msgid po2json fr.po --out app/translations/fr.json
```

```ts
// app/instance-initializers/translator.ts
import type ApplicationInstance from '@ember/application/instance'
import { gettext } from 'msgid/gettext'
import fr from '../translations/fr.json'

export function initialize(owner: ApplicationInstance) {
  // The locale is the .po file's Language header, as BCP 47.
  owner.register('translator:main', gettext(fr), { instantiate: false })
}

export default { initialize }
```

The adapter handles `Plural-Forms`, `msgctxt` and `msgid_plural`.

## ember-intl

`msgid/intl` wraps ember-intl's `intl` service (or any FormatJS `IntlShape`). It reads the
tracked `primaryLocale`, so `intl.setLocale()` re-renders Joinery's strings too:

```ts
// app/instance-initializers/translator.ts
import type ApplicationInstance from '@ember/application/instance'
import { intl } from 'msgid/intl'

export function initialize(owner: ApplicationInstance) {
  owner.register('translator:main', intl(owner.lookup('service:intl')), { instantiate: false })
}

export default { initialize }
```

The English, as ICU, is a source catalog for ember-intl's translations, under the same ids:

```sh
msgid icu @ember-joinery/ember/messages --out translations/en.json
```

Do not write this adapter yourself with `intl.exists(id)`. It is true for a translation that is an
empty string, and that translation then renders blank. `msgid/intl` counts a message as translated
only when `getTranslation(id, primaryLocale)` has text. Otherwise, it falls back to English.

## i18next

```ts
import i18n from 'i18next'
import { i18next } from 'msgid/i18next'

export const translator = i18next(i18n) // its locale is i18n.language
```

It looks up each message by its `id` (`id_one` and `id_other` for a plural, `{{name}}` for a
placeholder). `msgid i18next @ember-joinery/ember/messages --out locales/en/translation.json` writes
the English in that shape. i18next's language is not tracked. When the language changes, re-render
the components. Or keep the language in a tracked property of your own.

## Lingui

```ts
import { i18n } from '@lingui/core'
import { lingui } from 'msgid/lingui'

export const translator = lingui(i18n) // its locale is i18n.locale
```

Compile the catalogs with `lingui compile` before you load them. Lingui's production builds do not
compile ICU at runtime. The source catalog is msgid's ICU catalog, as for ember-intl.

## Without msgid

A translator over a catalog keyed by id needs only a few lines. It uses `format()` to give the
English for a message that the catalog does not have:

```ts
import { format, type Translator } from '@ember-joinery/primitives/i18n'
import catalog from './translations/fr.json' // { "joinery.toast.close": "Fermer", … }

export const translator: Translator = {
  locale: 'fr',
  t: (message, values) =>
    format({ ...message, message: catalog[message.id] || message.message }, values),
}
```

`format()` gives Joinery's English. It picks `plural` when `values.count` is not one, and fills in
each `{name}`.

## In your own components

`@ember-joinery/primitives/i18n` has the API that Joinery's own components use. Use it in your own
components to get the same translator (its [page under Primitives](/primitives/i18n.md) is the
reference):

```gts
import Component from '@glimmer/component'
import { hash } from '@ember/helper'
import { t, translate, type Message } from '@ember-joinery/primitives/i18n'

const saved: Message = {
  id: 'app.editor.saved',
  message: 'Saved {count} file',
  plural: 'Saved {count} files',
}

export default class Editor extends Component<{ Args: { count: number } }> {
  get status(): string {
    return translate(this, saved, { count: this.args.count })
  }

  <template>
    <p>{{this.status}}</p>
    <p>{{t saved (hash count=@count)}}</p>
  </template>
}
```

`translate(context, message, values)` asks the context's owner for `translator:main`. With no
translator, it formats the English itself. `t` does the same in a template. A template-only
component has no `this` to pass. `translator(context)` gives the translator itself, or `undefined`.

## Testing

`setupTranslator(hooks, translator)` from `@ember-joinery/test-support` registers a translator for
each test in a module. `pseudoTranslator` is a pseudo-locale (`en-XA`). It accents every string and
wraps it, `⟦Ćĺóśé⟧`, so you can see each string that skipped the translator:

```ts
import { pseudoTranslator, setupTranslator } from '@ember-joinery/test-support'

module('my form, translated', function (hooks) {
  setupRenderingTest(hooks)
  setupTranslator(hooks, pseudoTranslator)
})
```

The harnesses find parts by their `data-test-jn-*` attributes, not their English names. Thus, they
work the same in any language.
