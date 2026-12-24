import Component from '@glimmer/component'
import type Owner from '@ember/owner'
import { PasskeyList } from '@ember-joinery/auth'
import { DEMO_USER, useDemoAdapter } from './auth/demo.ts'

// The passkeys of the signed-in user. Add one, then remove it.
export default class AuthPasskeyListExample extends Component {
  constructor(owner: Owner, args: object) {
    super(owner, args)
    useDemoAdapter(this, 'cookie').signInAs(DEMO_USER)
  }

  <template>
    <div class="w-full max-w-md">
      <PasskeyList />
    </div>
  </template>
}
