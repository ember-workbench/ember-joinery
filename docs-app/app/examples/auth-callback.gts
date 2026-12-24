import Component from '@glimmer/component'
import type Owner from '@ember/owner'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { AuthCallback, AuthError } from '@ember-joinery/auth'
import { Button, ButtonGroup } from '@ember-joinery/ember'
import { useDemoAdapter } from './auth/demo.ts'

const ERRORS = {
  success: undefined,
  provider: () =>
    new AuthError('provider', 'The user cancelled the sign-in.', { providerCode: 'access_denied' }),
  stale: () => new AuthError('provider', 'Invalid state.', { providerCode: 'invalid_state' }),
}
type Outcome = keyof typeof ERRORS

// The callback route's page. Pick what the provider sends back. The demo shows the return
// path in place of a transition to it.
export default class AuthCallbackExample extends Component {
  @tracked outcome: Outcome = 'provider'
  @tracked signedInTo = ''

  constructor(owner: Owner, args: object) {
    super(owner, args)
    this.adapter.callbackError = ERRORS.provider()
  }

  get adapter() {
    return useDemoAdapter(this, 'redirect')
  }

  // One item, so a new pick renders a new callback.
  get runs(): Outcome[] {
    return [this.outcome]
  }

  pick = (outcome: Outcome) => {
    this.adapter.callbackError = ERRORS[outcome]?.()
    this.signedInTo = ''
    this.outcome = outcome
  }

  done = (returnTo: string) => (this.signedInTo = returnTo)

  <template>
    <div class="flex w-full max-w-sm flex-col gap-4">
      <ButtonGroup aria-label="What the provider sends back">
        <Button
          @variant="secondary"
          @size="sm"
          {{on "click" (fn this.pick "success")}}
        >Success</Button>
        <Button
          @variant="secondary"
          @size="sm"
          {{on "click" (fn this.pick "provider")}}
        >Error</Button>
        <Button @variant="secondary" @size="sm" {{on "click" (fn this.pick "stale")}}>Old link</Button>
      </ButtonGroup>
      {{#if this.signedInTo}}
        <p role="status">Signed in. The app now goes to {{this.signedInTo}}.</p>
      {{else}}
        {{#each this.runs key="@identity"}}
          <AuthCallback @url="/auth/callback?code=demo&state=demo" @onSignedIn={{this.done}} />
        {{/each}}
      {{/if}}
    </div>
  </template>
}
