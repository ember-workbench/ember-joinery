import Component from '@glimmer/component'
import type Owner from '@ember/owner'
import { SignInForm } from '@ember-joinery/auth'
import { useDemoAdapter } from './auth/demo.ts'

// A redirect adapter (Auth0 here). The form shows one button, which goes to the provider. The
// demo adapter stays on this page.
export default class AuthSignInRedirectExample extends Component {
  constructor(owner: Owner, args: object) {
    super(owner, args)
    useDemoAdapter(this, 'redirect')
  }

  <template>
    <div class="w-full max-w-sm">
      <SignInForm @title="Sign in to the studio" @returnTo="/studio/posts" />
    </div>
  </template>
}
