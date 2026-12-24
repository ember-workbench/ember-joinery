import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import Button, { type ButtonSize, type ButtonVariant } from '@ember-joinery/ember/components/button'
import Spinner from '@ember-joinery/ember/components/spinner'
import { translate } from '@ember-joinery/primitives/i18n'
import { messages } from '../messages.ts'
import { session } from '../session.ts'

export interface SignInButtonSignature {
  Args: {
    /** The local path to go to after the sign-in. Default: the current URL. */
    returnTo?: string
    /** The text. Default "Continue with <provider>", or "Sign in" for a cookie adapter. */
    label?: string
    /** Default `default`. */
    variant?: ButtonVariant
    /** Default `default`. */
    size?: ButtonSize
  }
  Element: HTMLButtonElement | HTMLAnchorElement
}

/**
 * Starts the sign-in of the adapter of `session(this)`: a redirect to the provider, or the
 * sign-in page of the app for a cookie adapter.
 *
 *   <SignInButton @size="sm" />
 */
export default class SignInButton extends Component<SignInButtonSignature> {
  @tracked busy = false

  get session() {
    return session(this)
  }

  get label(): string {
    if (this.args.label) return this.args.label
    const adapter = this.session.adapter
    if (!adapter || adapter.transport === 'cookie') return translate(this, messages.signInButton)
    return translate(this, messages.continueWith, { provider: adapter.provider })
  }

  start = async () => {
    if (this.busy) return
    this.busy = true
    try {
      await this.session.signIn(this.args.returnTo ?? this.session.router.currentURL ?? '/')
    } finally {
      if (!this.isDestroying) this.busy = false
    }
  }

  <template>
    <Button
      @variant={{@variant}}
      @size={{@size}}
      type="button"
      disabled={{this.busy}}
      @name="sign-in"
      {{on "click" this.start}}
      ...attributes
    >
      {{#if this.busy}}<Spinner />{{/if}}
      {{this.label}}
    </Button>
  </template>
}
