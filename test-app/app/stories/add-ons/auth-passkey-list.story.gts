import Component from '@glimmer/component'
import type Owner from '@ember/owner'
import { PasskeyList } from '@ember-joinery/auth'
import { createStoryProps } from '@jig-ts/ember'
import { useStoryAdapter } from './auth-demo.ts'

export const story = {
  name: 'Joinery Add-ons/Auth/Passkey List',
  props: createStoryProps({
    cancel: { type: 'boolean', label: 'The user closes the prompt', defaultValue: false },
  }),
}

class Demo extends Component<{ Args: { cancel: boolean } }> {
  constructor(owner: Owner, args: { cancel: boolean }) {
    super(owner, args)
    const adapter = useStoryAdapter(this, { signedIn: true })
    adapter.nextPasskey = args.cancel ? 'cancel' : 'ok'
  }

  <template>
    <div style="max-width: 28rem;"><PasskeyList /></div>
  </template>
}

const runs = () => [story.props.cancel]

export const template = <template>
  {{#each (runs) as |cancel|}}
    <Demo @cancel={{cancel}} />
  {{/each}}
</template>
