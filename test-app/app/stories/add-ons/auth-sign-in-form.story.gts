import Component from '@glimmer/component'
import type Owner from '@ember/owner'
import { SignInForm } from '@ember-joinery/auth'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'
import { useStoryAdapter } from './auth-demo.ts'

export const story = {
  name: 'Joinery Add-ons/Auth/Sign In Form',
  props: createStoryProps({
    title: { type: 'string', label: 'Title', defaultValue: 'Sign in to the studio' },
    redirect: { type: 'boolean', label: 'Redirect provider (Auth0)', defaultValue: false },
  }),
  actions: createStoryActions({
    onSignedIn: (returnTo: string) => `signed in, return to ${returnTo}`,
  }),
}

// The password is "secret".
class Demo extends Component<{ Args: { redirect: boolean } }> {
  constructor(owner: Owner, args: { redirect: boolean }) {
    super(owner, args)
    useStoryAdapter(this, { redirect: args.redirect })
  }

  <template>
    <div style="max-width: 24rem;">
      <SignInForm
        @title={{story.props.title}}
        @returnTo="/studio/posts"
        @onSignedIn={{story.actions.onSignedIn}}
      />
    </div>
  </template>
}

const runs = () => [story.props.redirect]

export const template = <template>
  {{#each (runs) as |redirect|}}
    <Demo @redirect={{redirect}} />
  {{/each}}
</template>
