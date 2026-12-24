import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { LiveTranslator, unlocalized } from 'test-app/tests/helpers/pseudo'
import { render, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { pseudoTranslator, setupTranslator, the } from '@ember-joinery/test-support'
import { AddonsPageHarness } from 'test-app/tests/helpers/harnesses/i18n/addons'
import { Carousel } from '@ember-joinery/carousel'
import { messages as carouselMessages } from '@ember-joinery/carousel/messages'
import { CodeBlock } from '@ember-joinery/code-block'
import { setupClipboard } from '@ember-joinery/code-block/test-support'
import type { UploadFile } from 'ember-file-upload'
import { FileUpload } from '@ember-joinery/file-upload'
import { FileUploadHarness } from '@ember-joinery/file-upload/test-support'
import { PhoneInput } from '@ember-joinery/maskito'
import {
  AuthCallback,
  AuthError,
  PasskeyList,
  SignInForm,
  UserMenu,
  memoryAdapter,
  session,
} from '@ember-joinery/auth'
import { SignInFormHarness, UserMenuHarness } from '@ember-joinery/auth/test-support'
import {
  DatePicker,
  DateRangePicker,
  PowerCalendar,
  PowerCalendarMultiple,
  PowerCalendarRange,
} from '@ember-joinery/power-calendar'
import { DatePickerHarness } from '@ember-joinery/power-calendar/test-support'
import { messages as calendarMessages } from '@ember-joinery/power-calendar/messages'
import { CarouselHarness } from '@ember-joinery/carousel/test-support'
import { format } from '@ember-joinery/primitives/i18n'
import { RichTextEditor } from '@ember-joinery/tiptap'
import { RichTextEditorHarness } from '@ember-joinery/tiptap/test-support'

// What a test passes in itself is written pseudo-localized, so only Joinery's own strings can
// show up unwrapped.
const SLIDES = ['⟦1⟧', '⟦2⟧']
const MARCH_4 = new Date(2026, 2, 4)
const RANGE = { from: new Date(2026, 2, 4), to: new Date(2026, 2, 6) }
// Dates, numbers and the names of months, days and countries are Intl's, not messages.
const INTL = [
  /^(Sun|Mon|Tues|Wednes|Thurs|Fri|Satur)day(, \w+ \d+, 2026)?$/,
  /^(Su|Mo|Tu|We|Th|Fr|Sa)$/,
  /^\w+ 2026$/,
  /^\+\d+$/,
  /^(Sun|Mon|Tue|Wed|Thu|Fri|Sat)$/,
  /^Mar 4 – 6, 2026$/,
  /^United States$/,
  /^\.txt$/,
]
const VARIANTS = [
  { name: 'a', label: '⟦a⟧', code: '⟦x⟧', note: '⟦note⟧' },
  { name: 'b', label: '⟦b⟧', code: '⟦y⟧' },
]

const page = () => new AddonsPageHarness()
const file = (name: string) => new File(['x'], name, { type: 'text/plain' })
const never = (_upload: UploadFile): Promise<unknown> => new Promise(() => {})
const fail = (_upload: UploadFile): Promise<unknown> => Promise.reject(new Error(''))

module('Integration | i18n | add-ons', function (hooks) {
  setupRenderingTest(hooks)
  setupClipboard(hooks)

  module('with the pseudo-locale', function (hooks) {
    setupTranslator(hooks, pseudoTranslator)

    test('every built-in string goes through the translator', async function () {
      await render(
        <template>
          <Carousel style="width: 320px; margin: 0 64px" as |c|>
            <c.Content>
              {{#each SLIDES as |n|}}<c.Item>{{n}}</c.Item>{{/each}}
            </c.Content>
            <c.Previous />
            <c.Next />
          </Carousel>
          <CodeBlock as |b|>
            <b.Header><b.Actions><b.CopyButton @value="⟦x⟧" /></b.Actions></b.Header>
            <b.Content @code="1" />
          </CodeBlock>
          <CodeBlock @variants={{VARIANTS}} />
          <PhoneInput aria-label="⟦phone⟧" />
          <label>⟦mobile⟧ <PhoneInput /></label>
          <PowerCalendar @defaultValue={{MARCH_4}} />
          {{! A fixed month: with no value, a calendar shows the month of today. }}
          <PowerCalendarMultiple @defaultCenter={{MARCH_4}} />
          <PowerCalendarRange @defaultCenter={{MARCH_4}} />
          <DateRangePicker @name="range" @defaultValue={{RANGE}} />
          <DatePicker @name="empty" />
          <RichTextEditor @label="⟦body⟧" />
        </template>,
      )
      // closed
      await the(unlocalized(undefined, INTL)).should.eql([])
      await page()
        .attributeOf('carousel', 'aria-roledescription')
        .should.equal(pseudoTranslator.t(carouselMessages.carousel))
      await new DatePickerHarness('range').open()
      // with a picker open
      await the(unlocalized(undefined, INTL)).should.eql([])
      await a11yAudit()
    })

    test('the file upload, its queue and its messages', async function () {
      await render(
        <template>
          <FileUpload @name="one" @upload={{never}} @accept=".txt" />
          <FileUpload @name="many" @multiple={{true}} @upload={{fail}} />
        </template>,
      )
      const one = new FileUploadHarness('one')
      // Its description is `@accept`, the caller's; a file's name, kind and size are the file's.
      const ACCEPT = [/\.txt$/, /^TXT$/, /^\d+ byte$/]
      // empty
      await the(unlocalized(undefined, ACCEPT)).should.eql([])
      await one.select(file('⟦a⟧.txt'))
      await one.drop(file('⟦b⟧.txt'), file('⟦c⟧.txt'))
      await new FileUploadHarness('many').select(file('⟦d⟧'))
      await the(one.leftOut?.startsWith('⟦')).should.be.true()
      // queued
      await one.read('uploading').should.eql(['⟦b⟧.txt'])
      await new FileUploadHarness('many').read('failed').should.eql(['⟦d⟧'])
      // queued, left out and failed
      await the(unlocalized(undefined, ACCEPT)).should.eql([])
      await one.drop(new File(['x'], '⟦e⟧.exe'))
      await the(one.rejected?.startsWith('⟦')).should.be.true()
      // turned away
      await the(unlocalized(undefined, ACCEPT)).should.eql([])
      await a11yAudit()
    })

    test("the rich text editor's tooltips and text styles, with Ctrl's keys", async function () {
      // The keys are words (Ctrl, Shift, Alt) off Apple's systems, which show ⌘, ⇧ and ⌥.
      const platform = Object.getOwnPropertyDescriptor(Navigator.prototype, 'platform')!
      Object.defineProperty(Navigator.prototype, 'platform', {
        get: () => 'Linux x86_64',
        configurable: true,
      })
      try {
        await render(<template><RichTextEditor @label="⟦body⟧" /></template>)
        const editor = new RichTextEditorHarness()
        // A key's own letter is the key's.
        const KEYS = [/^[A-Z0-9]$/]
        await editor.hoverTool('bold')
        await editor.read('tooltip', 'bold').should.match(/^⟦/)
        // a tooltip open
        await the(unlocalized(undefined, KEYS)).should.eql([])
        await editor.blockTypeMenu.open()
        // the text style menu open
        await the(unlocalized(undefined, KEYS)).should.eql([])
        await a11yAudit()
      } finally {
        Object.defineProperty(Navigator.prototype, 'platform', platform)
      }
    })

    test('the sign-in screens, in each state', async function () {
      const user = { id: 'joe', name: '⟦Joe⟧', method: 'passkey' as const }
      const passkeyList = [{ id: 'pk1', name: '⟦Key⟧', createdAt: '2026-12-08', lastUsedAt: null }]
      const cookie = memoryAdapter({ passkeyList })
      const s = session(this.owner).configure(cookie, { server: false })
      s.signedOutElsewhere = true
      await render(<template><SignInForm /></template>)
      await new SignInFormHarness().signIn('joe', 'wrong')
      await the(unlocalized()).should.eql([])

      cookie.signInAs(user)
      await s.ready
      await render(
        <template>
          <UserMenu />
          <PasskeyList />
        </template>,
      )
      await new UserMenuHarness().open()
      await the(unlocalized()).should.eql([])

      const redirect = memoryAdapter({ transport: 'bearer', provider: '⟦Okta⟧' })
      redirect.callbackError = new AuthError('provider', '⟦denied⟧', { providerCode: '⟦x⟧' })
      session(this.owner).configure(redirect, { server: false })
      await render(<template><AuthCallback /></template>)
      await the(unlocalized()).should.eql([])
      await a11yAudit()
    })

    test('an explicit argument beats the translator', async function () {
      await render(<template><PowerCalendar @label="Due" @previousMonthLabel="Back" /></template>)
      await page().attributeOf('calendar', 'aria-label').should.equal('Due')
      await page().locate('back').should.not.be.absent()
      await a11yAudit()
    })
  })

  module('with a translator in German', function (hooks) {
    setupTranslator(hooks, { locale: 'de', t: pseudoTranslator.t })

    test('the calendars take its locale, unless @locale is given', async function () {
      await render(<template><PowerCalendar @defaultValue={{MARCH_4}} /></template>)
      await page().textOf('calendar').should.include('März 2026')
      await render(<template><PowerCalendar @defaultValue={{MARCH_4}} @locale="fr" /></template>)
      await page().textOf('calendar').should.include('mars 2026')
      await a11yAudit()
    })
  })

  module('with a translator whose locale changes', function (hooks) {
    const live = new LiveTranslator()
    setupTranslator(hooks, live)
    hooks.beforeEach(() => {
      live.locale = 'en'
    })

    test("the carousel's slides are renamed in the new language", async function () {
      await render(
        <template>
          <Carousel style="width: 320px" as |c|>
            <c.Content>
              {{#each SLIDES as |n|}}<c.Item>{{n}}</c.Item>{{/each}}
            </c.Content>
          </Carousel>
        </template>,
      )
      const carousel = new CarouselHarness()
      await carousel.read('slideLabels').should.eql(['1 of 2', '2 of 2'])
      live.locale = 'en-XA'
      await settled()
      await carousel
        .read('slideLabels')
        .should.eql(
          [1, 2].map(index => pseudoTranslator.t(carouselMessages.slideLabel, { index, count: 2 })),
        )
      await a11yAudit()
    })
  })

  module('with a translated range separator', function (hooks) {
    setupTranslator(hooks, {
      locale: 'en-US',
      t: (message, values) =>
        message.id === calendarMessages.range.id
          ? format({ ...message, message: 'from {from} until {to}' }, values)
          : format(message, values),
    })

    test('the range picker reads back the range it wrote, and English', async function () {
      const state = { range: undefined as unknown }
      const set = (range: unknown) => (state.range = range)
      await render(
        <template>
          <DateRangePicker @name="stay" @trigger="input" @onValueChange={{set}} />
        </template>,
      )
      const stay = new DatePickerHarness('stay')
      await stay.typeDate('from Mar 4, 2026 until Mar 9, 2026')
      await the(state.range).should.eql({ from: new Date(2026, 2, 4), to: new Date(2026, 2, 9) })
      // written back
      await stay.read('text').should.equal('from Mar 4, 2026 until Mar 9, 2026')
      await stay.typeDate(stay.text)
      await the(state.range).should.eql({ from: new Date(2026, 2, 4), to: new Date(2026, 2, 9) })
      await stay.typeDate('Mar 1, 2026 - Mar 2, 2026')
      await the(state.range).should.eql({ from: new Date(2026, 2, 1), to: new Date(2026, 2, 2) })
      await stay.read('text').should.equal('from Mar 1, 2026 until Mar 2, 2026')
      await a11yAudit()
    })
  })

  test('with no translator, English', async function () {
    await render(<template><PowerCalendar /></template>)
    await page().attributeOf('calendar', 'aria-label').should.equal('Choose date')
    await a11yAudit()
  })
})
