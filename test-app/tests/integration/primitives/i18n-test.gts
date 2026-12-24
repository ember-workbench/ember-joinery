import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { hash } from '@ember/helper'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  format,
  t,
  translate,
  translator,
  type Message,
  type Translator,
} from '@ember-joinery/primitives/i18n'
import { pseudoTranslator, setupTranslator, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

const greeting: Message = { id: 'test.greeting', message: 'Hello, {name}' }
const files: Message = { id: 'test.files', message: '{count} file', plural: '{count} files' }

const upper: Translator = {
  locale: 'fr-CA',
  t: (message, values) => format(message, values).toUpperCase(),
}

module('Integration | primitives | i18n', function (hooks) {
  setupRenderingTest(hooks)

  test('format interpolates, and leaves an unknown placeholder as written', async function () {
    await the(format(greeting, { name: 'Ada' })).should.equal('Hello, Ada')
    await the(format(greeting)).should.equal('Hello, {name}')
    await the(format(greeting, { other: 1 })).should.equal('Hello, {name}')
    // String() of any value
    await the(format(greeting, { name: 0 })).should.equal('Hello, 0')
    // only its own values
    await the(format({ id: 'test.own', message: '{constructor}' }, {})).should.equal(
      '{constructor}',
    )
  })

  test("format picks the plural by English's plural rules", async function () {
    await the(format(files, { count: 1 })).should.equal('1 file')
    await the(format(files, { count: 0 })).should.equal('0 files')
    await the(format(files, { count: 2 })).should.equal('2 files')
    await the(format(files, { count: 2.5 })).should.equal('2.5 files')
    // only a number counts
    await the(format(files, { count: '2' })).should.equal('2 file')
    await the(format(files)).should.equal('{count} file')
  })

  test('with no translator, translate and t give English', async function () {
    await the(translator(this.owner)).should.be.undefined()
    await the(translate(this.owner, greeting, { name: 'Ada' })).should.equal('Hello, Ada')
    await render(
      <template>
        <p data-test-greeting>{{t greeting (hash name="Ada")}}</p>
      </template>,
    )
    await new FixtureHarness('greeting').textOf().should.equal('Hello, Ada')
    await a11yAudit()
  })

  module('with a translator', function (hooks) {
    setupTranslator(hooks, upper)

    test('translate and t use the registered translator', async function () {
      await the(translator(this.owner)).should.equal(upper)
      await the(translate(this.owner, greeting, { name: 'Ada' })).should.equal('HELLO, ADA')
      await render(
        <template>
          <p data-test-greeting>{{t greeting (hash name="Ada")}}</p>
        </template>,
      )
      await new FixtureHarness('greeting').textOf().should.equal('HELLO, ADA')
      await a11yAudit()
    })
  })

  module('the pseudo-locale', function (hooks) {
    setupTranslator(hooks, pseudoTranslator)

    test('wraps and accents the English, but not the values', async function () {
      const text = translate(this.owner, greeting, { name: 'Ada' })
      await the(text.startsWith('⟦') && text.endsWith('⟧')).should.be.true()
      // accented
      await the(text).should.not.equal('⟦Hello, Ada⟧')
      // the value as given
      await the(text.includes('Ada')).should.be.true()
      await the(
        translate(this.owner, files, { count: 2 })
          .replace(/[^\d ]/g, '')
          .trim(),
      ).should.equal('2')
      // the plural
      await the(translate(this.owner, files, { count: 2 }).includes('ś')).should.be.true()
      await the(pseudoTranslator.locale).should.equal('en-XA')
      await render(
        <template>
          <p data-test-greeting>{{t greeting (hash name="Ada")}}</p>
        </template>,
      )
      await new FixtureHarness('greeting').textOf().should.equal(text)
      await a11yAudit()
    })
  })
})
