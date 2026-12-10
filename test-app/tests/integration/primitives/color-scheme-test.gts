import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { destroy } from '@ember/destroyable'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  COLOR_SCHEME_STORAGE_KEY,
  ColorScheme,
  colorScheme,
  colorSchemeScript,
  getColorScheme,
  prefers,
  removeColorScheme,
  setColorScheme,
} from '@ember-joinery/primitives/color-scheme'
import { service } from '@ember-joinery/primitives/service'
import { setupColorScheme, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { PageHarness } from 'test-app/tests/helpers/harnesses/primitives/color-scheme'

const html = document.documentElement

/** The page, to read `<html>` and any element the test made. */
const page = () => new PageHarness()

/** What the mode toggle shows: `<preference> / <current>`. */
const shown = () => new FixtureHarness('output').textOf()

/** Clicks the mode toggle's button with `data-test-<id>`. */
const choose = (id: string) => new FixtureHarness(id).locate().click()

/** A mode toggle, as shadcn's dark-mode pages build one. */
const ModeToggle = <template>
  {{#let (service ColorScheme) as |scheme|}}
    <output data-test-output>{{scheme.preference}} / {{scheme.current}}</output>
    <button
      id="light"
      data-test-light
      type="button"
      {{on "click" (fn scheme.set "light")}}
    >Light</button>
    <button
      id="dark"
      data-test-dark
      type="button"
      {{on "click" (fn scheme.set "dark")}}
    >Dark</button>
    <button
      id="system"
      data-test-system
      type="button"
      {{on "click" (fn scheme.set "system")}}
    >System</button>
    <button id="toggle" data-test-toggle type="button" {{on "click" scheme.toggle}}>Toggle</button>
  {{/let}}
</template>

module('Integration | primitives | color-scheme', function (hooks) {
  setupRenderingTest(hooks)
  const system = setupColorScheme(hooks, { system: 'light' })

  test('it follows the system until the user chooses', async function () {
    await render(<template><ModeToggle /></template>)
    await shown().should.equal('system / light')
    await page().classesOf('html').should.not.include('dark')
    await the(html.style.colorScheme).should.equal('light')

    system.setSystem('dark')
    await settled()
    // the OS switched to dark mode
    await shown().should.equal('system / dark')
    await page().classesOf('html').should.include('dark')
    await the(html.style.colorScheme).should.equal('dark')
    // following the system saves nothing
    await the(system.stored).should.be.null()
    await a11yAudit()
  })

  test('a choice is applied, saved, and wins over the system', async function () {
    await render(<template><ModeToggle /></template>)
    await choose('dark')
    await shown().should.equal('dark / dark')
    await page().classesOf('html').should.include('dark')
    await the(system.stored).should.equal('dark')

    system.setSystem('light')
    await settled()
    // the system no longer decides
    await page().classesOf('html').should.include('dark')

    await choose('toggle')
    // toggle goes to the other one
    await shown().should.equal('light / light')
    await page().classesOf('html').should.not.include('dark')

    await choose('system')
    await shown().should.equal('system / light')
    // choosing the system is saved too
    await the(system.stored).should.equal('system')
    await a11yAudit()
  })

  test('the saved choice is read at the start', async function () {
    localStorage.setItem(COLOR_SCHEME_STORAGE_KEY, 'dark')
    await render(<template><ModeToggle /></template>)
    await shown().should.equal('dark / dark')
    await page().classesOf('html').should.include('dark')
    await a11yAudit()
  })

  test('an unknown saved value is ignored', async function () {
    localStorage.setItem(COLOR_SCHEME_STORAGE_KEY, 'sepia')
    await render(<template><ModeToggle /></template>)
    await shown().should.equal('system / light')
    await a11yAudit()
  })

  test('a choice made in another tab applies here', async function () {
    await render(<template><ModeToggle /></template>)
    system.fromAnotherTab('dark')
    await settled()
    await shown().should.equal('dark / dark')
    await page().classesOf('html').should.include('dark')

    system.fromAnotherTab(null)
    await settled()
    // cleared there, it follows the system again
    await shown().should.equal('system / light')
    await a11yAudit()
  })

  test('saved says what is saved, and clear() forgets it', async function () {
    await render(<template><ModeToggle /></template>)
    const scheme = colorScheme(this.owner)
    // nothing saved before the user chooses
    await the(scheme.saved).should.be.null()

    await choose('dark')
    await the(scheme.saved).should.equal('dark')

    scheme.clear()
    await settled()
    await the(scheme.saved).should.be.null()
    // removed from storage
    await the(system.stored).should.be.null()
    // back to following the system
    await shown().should.equal('system / light')
    await page().classesOf('html').should.not.include('dark')

    system.fromAnotherTab('dark')
    await settled()
    // a choice from another tab counts
    await the(scheme.saved).should.equal('dark')
    await a11yAudit()
  })

  test('one instance per app, from JavaScript or a template', async function () {
    await render(<template><ModeToggle /></template>)
    const scheme = colorScheme(this.owner)
    await the(scheme).should.equal(service(this.owner, ColorScheme))
    scheme.set('dark')
    await settled()
    // the template sees the same instance
    await shown().should.equal('dark / dark')
    await the(scheme.isDark).should.be.true()
    await the(scheme.isLight).should.be.false()
    await a11yAudit()
  })

  test('onChange hears each change of the scheme in effect', async function () {
    const scheme = colorScheme(this.owner)
    const heard: string[] = []
    const stop = scheme.onChange((current, preference) => heard.push(`${current}:${preference}`))
    scheme.set('dark')
    scheme.set('dark')
    scheme.set('system')
    system.setSystem('dark')
    stop()
    scheme.set('light')
    await the(heard).should.eql(['dark:dark', 'light:system', 'dark:system'])
    await a11yAudit()
  })

  test('configure() sets the storage key, classes and element', async function () {
    const element = document.createElement('div')
    document.body.append(element)
    localStorage.setItem('my-theme', 'dark')
    try {
      const scheme = colorScheme(this.owner).configure({
        storageKey: 'my-theme',
        element,
        darkClass: 'theme-dark',
        lightClass: 'theme-light',
      })
      // the new key was read
      await the(scheme.current).should.equal('dark')
      await page().classesOf(element).should.include('theme-dark')
      await page().classesOf(element).should.not.include('theme-light')
      await the(element.style.colorScheme).should.equal('dark')
      // <html> was left alone
      await page().classesOf('html').should.not.include('dark')
      // <html> was put back
      await the(html.style.colorScheme).should.equal('')

      scheme.set('light')
      await page().classesOf(element).should.include('theme-light')
      await page().classesOf(element).should.not.include('theme-dark')
      await the(localStorage.getItem('my-theme')).should.equal('light')
      // nothing under the default key
      await the(system.stored).should.be.null()
    } finally {
      localStorage.removeItem('my-theme')
      element.remove()
    }
    await a11yAudit()
  })

  test('with storageKey null, nothing is saved', async function () {
    const scheme = colorScheme(this.owner).configure({ storageKey: null })
    scheme.set('dark')
    await the(system.stored).should.be.null()
    await page().classesOf('html').should.include('dark')
    await a11yAudit()
  })

  test('disableTransitionOnChange turns transitions off for the change', async function () {
    const scheme = colorScheme(this.owner).configure({ disableTransitionOnChange: true })
    const before = page().styles.length
    scheme.set('dark')
    const added = page().styles.at(-1)!
    await page()
      .read('styles')
      .should.have.length(before + 1)
    await the(added.textContent!).should.include('transition:none!important')
    await settled()
    // then removed
    await page().read('styles').should.have.length(before)
    await a11yAudit()
  })

  test('<html> is put back when the app is destroyed', async function () {
    html.classList.add('dark')
    try {
      const scheme = colorScheme(this.owner)
      await the(scheme.current).should.equal('light')
      // it applied the light scheme
      await page().classesOf('html').should.not.include('dark')
      destroy(scheme)
      await settled()
      // the class it found is back
      await page().classesOf('html').should.include('dark')
      await the(html.style.colorScheme).should.equal('')
    } finally {
      html.classList.remove('dark')
    }
    await a11yAudit()
  })

  test('colorSchemeScript() applies the saved scheme before the app runs', async function () {
    localStorage.setItem(COLOR_SCHEME_STORAGE_KEY, 'dark')
    try {
      new Function(colorSchemeScript())()
      await page().classesOf('html').should.include('dark')
      await the(html.style.colorScheme).should.equal('dark')

      localStorage.setItem(COLOR_SCHEME_STORAGE_KEY, 'system')
      new Function(colorSchemeScript())()
      // system resolves to the light system
      await page().classesOf('html').should.not.include('dark')

      localStorage.removeItem(COLOR_SCHEME_STORAGE_KEY)
      new Function(colorSchemeScript({ defaultPreference: 'dark', darkClass: 'night' }))()
      // the default and class options are used
      await page().classesOf('html').should.include('night')
    } finally {
      html.classList.remove('dark', 'night')
      html.style.removeProperty('color-scheme')
    }
    await a11yAudit()
  })

  test('the helpers read and write color-scheme directly', async function () {
    await the(prefers.dark()).should.be.false()
    await the(prefers.light()).should.be.true()
    system.setSystem('dark')
    await the(prefers.dark()).should.be.true()

    const element = document.createElement('div')
    setColorScheme(element, 'dark')
    await the(getColorScheme(element)).should.equal('dark')
    removeColorScheme(element)
    await the(getColorScheme(element)).should.equal('')

    setColorScheme('dark')
    // with no element, <html>
    await the(getColorScheme()).should.equal('dark')
    removeColorScheme()
    await the(getColorScheme()).should.equal('')
    await a11yAudit()
  })
})
