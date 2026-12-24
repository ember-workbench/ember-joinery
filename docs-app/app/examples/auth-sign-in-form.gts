import Component from '@glimmer/component'
import type Owner from '@ember/owner'
import { tracked } from '@glimmer/tracking'
import { SignInForm } from '@ember-joinery/auth'
import { useDemoAdapter } from './auth/demo.ts'

// A cookie session with passkeys. The password is "secret". Use any other password to see the
// error. The demo shows the return path in place of a transition to it.
export default class AuthSignInFormExample extends Component {
  @tracked signedInTo = ''

  constructor(owner: Owner, args: object) {
    super(owner, args)
    useDemoAdapter(this, 'cookie')
  }

  done = (returnTo: string) => (this.signedInTo = returnTo)

  <template>
    <div class="w-full max-w-sm">
      {{#if this.signedInTo}}
        <p role="status">Signed in. The app now goes to {{this.signedInTo}}.</p>
      {{else}}
        <SignInForm
          @title="Sign in to the studio"
          @returnTo="/studio/posts"
          @onSignedIn={{this.done}}
        />
      {{/if}}
    </div>
  </template>
}
