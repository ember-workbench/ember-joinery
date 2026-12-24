import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  ButtonHarness,
  DialogHarness,
  DrawerHarness,
  InputHarness,
  child,
} from '@ember-joinery/test-support'
import DrawerDialog from 'docs-app/examples/drawer-dialog'

/** The profile form, in whichever of the two it is. */
class ProfileDrawer extends DrawerHarness {
  @child(InputHarness, { index: 0 }) declare email: InputHarness
  @child(InputHarness, { index: 1 }) declare username: InputHarness
}

class ProfileDialog extends DialogHarness {
  @child(InputHarness, { index: 0 }) declare email: InputHarness
  @child(InputHarness, { index: 1 }) declare username: InputHarness
}

/** A stand-in for `matchMedia`, whose answer the test changes as a resized window would. */
class FakeMedia {
  matches: boolean
  #listeners = new Set<() => void>()
  constructor(matches: boolean) {
    this.matches = matches
  }
  addEventListener(_: string, listener: () => void) {
    this.#listeners.add(listener)
  }
  removeEventListener(_: string, listener: () => void) {
    this.#listeners.delete(listener)
  }
  change(matches: boolean) {
    this.matches = matches
    for (const listener of this.#listeners) listener()
  }
}

module('Example | drawer-dialog', function (hooks) {
  setupRenderingTest(hooks)

  let original: typeof window.matchMedia
  let media: FakeMedia
  hooks.beforeEach(function () {
    original = window.matchMedia
    media = new FakeMedia(false)
    window.matchMedia = (() => media) as unknown as typeof window.matchMedia
  })
  hooks.afterEach(function () {
    window.matchMedia = original
  })

  test('on a phone, the profile form is in a drawer', async function () {
    await render(<template><DrawerDialog /></template>)
    const drawer = new ProfileDrawer()
    await drawer.textOf('trigger').should.equal('Edit Profile')
    await drawer.open()
    await drawer.read('direction').should.equal('bottom')
    await drawer.read('label').should.equal('Edit profile')
    await drawer
      .read('descriptionText')
      .should.equal("Make changes to your profile here. Click save when you're done.")
    await drawer.email.read('value').should.equal('shadcn@example.com')
    await drawer.email.read('label').should.equal('Email')
    await drawer.username.read('value').should.equal('@shadcn')
    await drawer.username.read('label').should.equal('Username')
    // focus is on the drawer, so a phone's keyboard stays down
    await drawer.isFocusedAt('content').should.be.true()
    await a11yAudit()

    await drawer
      .findAll(ButtonHarness)
      .find(button => button.text === 'Cancel')!
      .click()
    // Cancel closes it
    await drawer.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('on a wider screen, the same form is in a dialog, and it follows the width', async function () {
    media.matches = true
    await render(<template><DrawerDialog /></template>)
    const dialog = new ProfileDialog()
    // no drawer
    await new DrawerHarness().read('exists').should.be.false()
    await dialog.open()
    await dialog.read('label').should.equal('Edit profile')
    // a dialog focuses its first field
    await dialog.email.read('isFocused').should.be.true()
    await dialog.username.read('value').should.equal('@shadcn')
    await a11yAudit()
    await dialog.close()
    await dialog.read('isOpen').should.be.false()

    media.change(false)
    await settled()
    // narrowed, the dialog gives way
    await dialog.read('exists').should.be.false()
    // to a drawer
    await new DrawerHarness().read('exists').should.be.true()
    await a11yAudit()
  })
})
