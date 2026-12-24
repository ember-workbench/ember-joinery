import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AvatarHarness, ButtonHarness, DropdownMenuHarness, the } from '@ember-joinery/test-support'
import AvatarDropdown from 'docs-app/examples/avatar-dropdown'

/**
 * Upstream draws the initials `--muted-foreground` on `--muted`, 4.34:1 in the default theme,
 * under the 4.5:1 WCAG AA asks of their 14px text (the Avatar page's Accessibility notes say
 * how an app can darken it). So the audit runs every rule but colour contrast over the whole
 * example, then colour contrast over all of it but the initials.
 */
const ALL_BUT_CONTRAST = { rules: { 'color-contrast': { enabled: false } } }
const BUT_THE_INITIALS = {
  include: [['#ember-testing-container']],
  exclude: [['[data-slot="avatar-fallback"]']],
  runOnly: ['color-contrast'],
}

module('Example | avatar-dropdown', function (hooks) {
  setupRenderingTest(hooks)

  test('a round ghost button with an avatar opens a menu with a destructive Log out', async function () {
    // render() waits for the image to load, or to fail where there is no network.
    await render(<template><AvatarDropdown /></template>)
    const menu = new DropdownMenuHarness()
    const button = new ButtonHarness()
    // the button is the trigger
    await menu.read('trigger').should.equal(button.element)
    await button.read('variant').should.equal('ghost')
    await button.read('size').should.equal('icon')
    await button.classesOf().should.include('rounded-full')
    const avatar = button.find(AvatarHarness)
    // the image has loaded or failed
    await the(avatar.isLoaded || avatar.isError).should.be.true()
    // The avatar names the button (the audit's button-name rule checks it has one).
    await avatar.read('label').should.equal(avatar.isLoaded ? 'shadcn' : 'CN')
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_INITIALS)

    await menu.open()
    await menu.read('isShown').should.be.true()
    // w-32
    await menu.styleOf('content', 'width').should.equal('128px')
    await menu.read('items').should.eql(['Profile', 'Billing', 'Settings', 'Log out'])
    await menu.read('separators').should.equal(1)
    await menu.read('variant', 'Log out').should.equal('destructive')
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_INITIALS)

    await menu.select('Profile')
    // choosing an item closes it
    await menu.read('isOpen').should.be.false()
  })
})
