import Component from '@glimmer/component'
import type Owner from '@ember/owner'
import { UserMenu } from '@ember-joinery/auth'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'
import { useStoryAdapter } from './auth-demo.ts'

export const story = {
  name: 'Joinery Add-ons/Auth/User Menu',
  props: createStoryProps({
    signedIn: { type: 'boolean', label: 'Signed in', defaultValue: true },
  }),
  actions: createStoryActions({
    onPasskeys: () => 'open the passkeys page',
  }),
}

class Demo extends Component<{ Args: { signedIn: boolean } }> {
  constructor(owner: Owner, args: { signedIn: boolean }) {
    super(owner, args)
    useStoryAdapter(this, { signedIn: args.signedIn })
  }

  <template><UserMenu @onPasskeys={{story.actions.onPasskeys}} /></template>
}

const runs = () => [story.props.signedIn]

export const template = <template>
  {{#each (runs) as |signedIn|}}
    <Demo @signedIn={{signedIn}} />
  {{/each}}
</template>
