import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import {
  Button,
  Field,
  FieldDescription,
  FieldGroup,
  FieldLabel,
  FieldSeparator,
  Input,
} from '@ember-joinery/ember'
import { PRODUCT } from './data.ts'

/** The sign-in form: a heading, two fields, the submit button and one single-sign-on button. */
export default class SignInForm extends Component<{ Element: HTMLFormElement }> {
  @tracked email = ''

  /** The address that signs in, after the form submits. In an app, call your session here. */
  @tracked pending = ''

  get status(): string {
    return this.pending ? `Signing in as ${this.pending}…` : ''
  }

  setEmail = (value: string): void => {
    this.email = value
  }

  submit = (event: SubmitEvent): void => {
    event.preventDefault()
    this.pending = this.email
  }

  <template>
    <form class="flex w-full max-w-sm flex-col gap-6" ...attributes {{on "submit" this.submit}}>
      <div class="flex flex-col gap-1">
        <h1 class="m-0 text-2xl font-semibold tracking-tight">Sign in to {{PRODUCT}}</h1>
        <p class="m-0 text-sm text-muted-foreground">Use the email address of your workspace.</p>
      </div>
      <FieldGroup>
        <Field>
          <FieldLabel for="auth-email">Email</FieldLabel>
          <Input
            id="auth-email"
            type="email"
            autocomplete="email"
            placeholder="you@example.com"
            required
            class="max-md:h-11"
            @value={{this.email}}
            @onValueChange={{this.setEmail}}
          />
        </Field>
        <Field>
          <div class="flex items-center justify-between">
            <FieldLabel for="auth-password">Password</FieldLabel>
            <a href="#" class="text-sm text-foreground underline-offset-4 hover:underline">Forgot
              it?</a>
          </div>
          <Input
            id="auth-password"
            type="password"
            autocomplete="current-password"
            required
            class="max-md:h-11"
          />
        </Field>
        <Field>
          <Button @name="sign-in" type="submit" class="max-md:h-11">Sign in</Button>
          <p role="status" class="m-0 text-center text-sm empty:hidden">{{this.status}}</p>
        </Field>
        <FieldSeparator>or</FieldSeparator>
        <Field>
          <Button @name="sso" @variant="outline" type="button" class="max-md:h-11">
            Continue with SSO
          </Button>
          <FieldDescription class="text-center">
            New to
            {{PRODUCT}}?
            <a href="#" data-auth-sign-up>Sign up</a>
          </FieldDescription>
        </Field>
      </FieldGroup>
    </form>
  </template>
}
