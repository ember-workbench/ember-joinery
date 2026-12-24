import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { click, render } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  NativeForm,
  dataFromEvent,
  type NativeFormData,
  type NativeFormEventType,
} from '@ember-joinery/primitives/native-form'
import { Checkbox } from '@ember-joinery/ember'
import { CheckboxHarness, NativeFormHarness, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

module('Integration | primitives | native-form', function (hooks) {
  setupRenderingTest(hooks)

  test('each input hands over the whole form’s data; a submit too, without a page load', async function () {
    const calls: Array<[NativeFormData, NativeFormEventType, string]> = []
    const record = (data: NativeFormData, type: NativeFormEventType, event: Event) =>
      calls.push([data, type, event.type])
    await render(
      <template>
        <NativeForm @name="profile" @onChange={{record}}>
          <label>First Name <input name="firstName" value="Gwen" /></label>
          <fieldset>
            <legend>Travel to a universe</legend>
            <label>65 <input name="universe" type="radio" value="65" /></label>
            <label>616 <input name="universe" type="radio" value="616" /></label>
          </fieldset>
          <button type="submit">Save</button>
        </NativeForm>
      </template>,
    )
    const profile = new NativeFormHarness('profile')
    await profile.tagNameOf('form').should.equal('form')
    await profile.attributeOf('form', 'data-test-jn').should.equal('native-form')
    await profile.fillIn('firstName', 'Miles')
    await the(calls.at(-1)).should.eql([{ firstName: 'Miles', universe: null }, 'input', 'input'])
    await profile.choose('universe', '616')
    await the(calls.at(-1)![0]).should.eql({ firstName: 'Miles', universe: '616' })
    await profile.read('entries').should.eql({ firstName: 'Miles', universe: '616' })

    await profile.submit()
    const [data, type, eventType] = calls.at(-1)!
    await the(data).should.eql({ firstName: 'Miles', universe: '616' })
    await the(type).should.equal('submit')
    await the(eventType).should.equal('submit')
    // the page did not load
    await the(window.location.search).should.not.include('firstName')
    await a11yAudit()
  })

  test('numbers, checkboxes, several values and selects come out as dataFromEvent reads them', async function () {
    let latest: NativeFormData = {}
    const record = (data: NativeFormData) => (latest = data)
    await render(
      <template>
        <NativeForm @onChange={{record}}>
          <label>Age <input name="age" type="number" value="30" /></label>
          <label>Subscribe <input name="subscribe" type="checkbox" /></label>
          <label>Red <input name="colours" type="checkbox" value="red" /></label>
          <label>Blue <input name="colours" type="checkbox" value="blue" /></label>
          <label>Size
            <select name="size">
              <option value="s">Small</option>
              <option value="m">Medium</option>
            </select>
          </label>
          <button type="submit">Save</button>
        </NativeForm>
      </template>,
    )
    const form = new NativeFormHarness()
    await form.toggle('subscribe')
    await form.toggle('colours', 'blue')
    await form.select('size', 'm')
    await the(latest).should.eql({ age: 30, subscribe: true, colours: ['blue'], size: 'm' })
    await a11yAudit()
  })

  test('Joinery’s button controls take part through their hidden inputs', async function () {
    let latest: NativeFormData = {}
    const record = (data: NativeFormData) => (latest = data)
    await render(
      <template>
        <NativeForm @onChange={{record}}>
          <Checkbox name="terms" id="terms" />
          <label for="terms">Accept terms</label>
        </NativeForm>
      </template>,
    )
    await new CheckboxHarness().check()
    await the(latest).should.eql({ terms: 'on' })
    await a11yAudit()
  })

  test('a disabled field is null, whatever its name', async function () {
    let latest: NativeFormData = {}
    const read = (event: Event) => {
      event.preventDefault()
      latest = dataFromEvent(event)
    }
    await render(
      <template>
        <form {{on "submit" read}}>
          <input name="city" value="Berlin" aria-label="City" disabled />
          <input name="constructor" value="Ada" aria-label="Constructor" disabled />
          <button type="submit">Save</button>
        </form>
      </template>,
    )
    await click('button')
    await the(Object.entries(latest)).should.eql([
      ['city', null],
      ['constructor', null],
    ])
  })

  test('dataFromEvent() reads a form of your own', async function () {
    let latest: NativeFormData = {}
    const save = (event: SubmitEvent) => {
      event.preventDefault()
      latest = dataFromEvent(event)
    }
    await render(
      <template>
        <form data-test-own {{on "submit" save}}>
          <label>Name <input name="name" value="Ada" /></label>
          <button type="submit" data-test-save>Save</button>
        </form>
      </template>,
    )
    await new FixtureHarness('save').locate().click()
    await the(latest).should.eql({ name: 'Ada' })
    await a11yAudit()
  })

  test('keyboard: Enter in a field submits the form, as the browser does; not in a textarea', async function () {
    const calls: Array<[NativeFormData, NativeFormEventType]> = []
    const record = (data: NativeFormData, type: NativeFormEventType) => calls.push([data, type])
    await render(
      <template>
        <NativeForm @name="search" @onChange={{record}}>
          <label>Query <input name="query" type="search" value="ember" /></label>
          <label>Notes <textarea name="notes"></textarea></label>
          <button type="submit" name="intent" value="search">Search</button>
        </NativeForm>
        <NativeForm @name="lone" @onChange={{record}}>
          <label>Code <input name="code" value="1234" /></label>
        </NativeForm>
        <NativeForm @name="held" @onChange={{record}}>
          <label>Name <input name="name" value="Ada" /></label>
          <button type="submit" disabled>Save</button>
        </NativeForm>
      </template>,
    )
    const search = new NativeFormHarness('search')
    await search.pressEnter('query')
    // its default button submits it, and is the submitter
    await the(calls.at(-1)).should.eql([{ query: 'ember', notes: '', intent: 'search' }, 'submit'])
    const before = calls.length
    await search.pressEnter('notes')
    // Enter in a textarea is a new line, not a submit
    await the(calls).should.have.length(before)

    await new NativeFormHarness('lone').pressEnter('code')
    // a lone field submits alone
    await the(calls.at(-1)).should.eql([{ code: '1234' }, 'submit'])

    const count = calls.length
    await new NativeFormHarness('held').pressEnter('name')
    // a disabled default button holds the form back
    await the(calls).should.have.length(count)
    // the page did not load
    await the(window.location.search).should.not.include('query')
    await a11yAudit()
  })

  test('RTL: a form right to left hands over its fields as written', async function () {
    let latest: NativeFormData = {}
    let type: NativeFormEventType | undefined
    const record = (data: NativeFormData, eventType: NativeFormEventType) => {
      latest = data
      type = eventType
    }
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <NativeForm @name="profile" @onChange={{record}}>
            <label>الاسم <input name="الاسم" value="أحمد" /></label>
            <label>العمر <input name="age" type="number" value="30" /></label>
            <button type="submit">حفظ</button>
          </NativeForm>
        </DirectionProvider>
      </template>,
    )
    const profile = new NativeFormHarness('profile')
    await profile.styleOf('form', 'direction').should.equal('rtl')
    await profile.fillIn('الاسم', 'سارة')
    await the(latest).should.eql({ الاسم: 'سارة', age: 30 })
    await the(type).should.equal('input')
    await profile.pressEnter('age')
    await the(latest).should.eql({ الاسم: 'سارة', age: 30 })
    // Enter submits right to left too
    await the(type).should.equal('submit')
    await a11yAudit()
  })

  test('the harness fails clearly for a control it has not got', async function (assert) {
    const noop = () => {}
    await render(<template><NativeForm @onChange={{noop}} /></template>)
    assert.throws(() => new NativeFormHarness().controls('missing'), /no control named "missing"/)
    await a11yAudit()
  })
})
