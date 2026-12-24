import { module, test } from 'qunit'
import { setupApplicationTest } from 'test-app/tests/helpers'
import { currentURL, visit } from '@ember/test-helpers'
import { LinkTo } from '@ember/routing'
import Component from '@glimmer/component'
import { service } from '@ember/service'
import type RouterService from '@ember/routing/router-service'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Tabs } from '@ember-joinery/primitives/tabs'
import { TabsHarness, setupRouting, the } from '@ember-joinery/test-support'

/** Link tabs, as an app writes them: each a LinkTo, the selection the current route. */
class SettingsNav extends Component<{ Blocks: { default: [] } }> {
  @service declare router: RouterService

  get current(): string {
    return this.router.currentRouteName ?? ''
  }

  <template>
    <Tabs @name="settings" @value={{this.current}} as |t|>
      <t.List aria-label="Settings">
        <LinkTo @route="profile" {{t.trigger value="profile"}}>Profile</LinkTo>
        <LinkTo @route="billing" {{t.trigger value="billing"}}>Billing</LinkTo>
      </t.List>
      <t.Content @value={{t.value}}>{{yield}}</t.Content>
    </Tabs>
  </template>
}

module('Application | primitives | tabs', function (hooks) {
  setupApplicationTest(hooks)

  test('link tabs follow the route: a click navigates, and the selection comes back from the URL', async function () {
    setupRouting(this.owner, function () {
      this.route('profile')
      this.route('billing')
    })
    this.owner.register(
      'template:application',
      <template>
        <SettingsNav>{{outlet}}</SettingsNav>
      </template>,
    )
    this.owner.register('template:profile', <template>Your profile</template>)
    this.owner.register('template:billing', <template>Your plan</template>)

    await visit('/profile')
    const settings = new TabsHarness('settings')
    await settings.read('isLink', 'profile').should.be.true()
    await settings.attributeOf(settings.trigger('profile'), 'href').should.equal('/profile')
    await settings.read('selected').should.equal('profile')
    // the outlet, in the one panel
    await settings.read('panelText').should.equal('Your profile')

    await settings.focus('profile')
    await settings.press('ArrowRight')
    await settings.read('focused').should.equal('billing')
    // moving focus does not navigate
    await the(currentURL()).should.equal('/profile')
    await settings.read('selected').should.equal('profile')

    await settings.select('billing')
    await the(currentURL()).should.equal('/billing')
    // from the route
    await settings.read('selected').should.equal('billing')
    await settings.read('panelText').should.equal('Your plan')

    await visit('/profile')
    // and back, as the URL changes
    await settings.read('selected').should.equal('profile')
    await a11yAudit()
  })
})
