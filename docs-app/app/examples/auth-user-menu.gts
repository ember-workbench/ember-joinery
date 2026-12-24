import Component from '@glimmer/component'
import type Owner from '@ember/owner'
import { tracked } from '@glimmer/tracking'
import { UserMenu } from '@ember-joinery/auth'
import { DEMO_USER, useDemoAdapter } from './auth/demo.ts'

// Signed in, the menu has the user, Passkeys and Sign out. Signed out, it is a Sign in button.
export default class AuthUserMenuExample extends Component {
  @tracked opened = 0

  constructor(owner: Owner, args: object) {
    super(owner, args)
    const adapter = useDemoAdapter(this, 'cookie')
    adapter.signInAs(DEMO_USER)
  }

  passkeys = () => this.opened++

  <template>
    <div class="flex items-center gap-4">
      <UserMenu @onPasskeys={{this.passkeys}} />
      {{#if this.opened}}
        <p role="status">The app now opens the passkeys page.</p>
      {{/if}}
    </div>
  </template>
}
