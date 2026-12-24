import Component from '@glimmer/component'
import type Owner from '@ember/owner'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { waitForPromise } from '@ember/test-waiters'
import Button from '@ember-joinery/ember/components/button'
import Card from '@ember-joinery/ember/components/card'
import Spinner from '@ember-joinery/ember/components/spinner'
import { t, translate } from '@ember-joinery/primitives/i18n'
import { AuthError } from '../adapter.ts'
import { messages } from '../messages.ts'
import { session } from '../session.ts'

export interface AuthCallbackSignature {
  Args: {
    /** The URL that the provider sent the user back to. Default: the current URL. */
    url?: string
    /** Where "Go to the home page" goes. Default `/`. */
    home?: string
    /** Called with the return path, in place of the default: a transition to it. */
    onSignedIn?: (returnTo: string) => void
  }
  Element: HTMLDivElement
}

// The OAuth errors that mean the code or the state is old or was used before.
const STALE = new Set(['invalid_grant', 'invalid_state', 'missing_transaction'])

/**
 * The page of the callback route (`/auth/callback`). It completes a redirect sign-in, then
 * goes to the return path. On an error it shows the provider's text as plain text, with Try
 * again and Go to the home page.
 *
 *   // app/router.ts
 *   this.route('auth-callback', { path: '/auth/callback' })
 *   // app/templates/auth-callback.gts
 *   <template><AuthCallback /></template>
 */
export default class AuthCallback extends Component<AuthCallbackSignature> {
  @tracked error: AuthError | undefined

  constructor(owner: Owner, args: AuthCallbackSignature['Args']) {
    super(owner, args)
    void this.complete()
  }

  get session() {
    return session(this)
  }

  get stale(): boolean {
    const e = this.error
    return Boolean(
      e && (STALE.has(e.providerCode ?? '') || /state|transaction|used/i.test(e.message)),
    )
  }

  get providerText(): string {
    const e = this.error
    const text = [e?.providerCode, e?.message].filter(Boolean).join(': ')
    return translate(this, messages.callbackProvider, {
      provider: this.session.adapter?.provider ?? '',
      text,
    })
  }

  complete = async () => {
    if (this.session.isServer) return
    try {
      await this.session.ready
      const url = new URL(this.args.url ?? location.href, location.origin)
      const returnTo = await waitForPromise(this.session.handleCallback(url))
      if (this.args.onSignedIn) this.args.onSignedIn(returnTo)
      else this.session.router.transitionTo(returnTo)
    } catch (e) {
      if (this.isDestroying) return
      this.error = e instanceof AuthError ? e : new AuthError('provider', String(e))
    }
  }

  tryAgain = () => void this.session.signIn('/')

  <template>
    <div data-test-jn="auth-callback" ...attributes>
      {{#if this.error}}
        <Card as |c|>
          <c.Header>
            <c.Title>{{t messages.callbackFailed}}</c.Title>
            <c.Description data-test-jn-part="reason">
              {{#if this.stale}}
                {{t messages.callbackStale}}
              {{else}}
                {{this.providerText}}
              {{/if}}
            </c.Description>
          </c.Header>
          <c.Footer>
            <Button type="button" data-test-jn-part="try-again" {{on "click" this.tryAgain}}>
              {{t messages.tryAgain}}
            </Button>
            <Button @variant="ghost" @as="a" href={{if @home @home "/"}}>
              {{t messages.goHome}}
            </Button>
          </c.Footer>
        </Card>
      {{else}}
        <p role="status" data-test-jn-part="working">
          <Spinner />
          {{t messages.callbackWorking}}
        </p>
      {{/if}}
    </div>
  </template>
}
