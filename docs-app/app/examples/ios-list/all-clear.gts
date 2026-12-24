import { on } from '@ember/modifier'
import type { TOC } from '@ember/component/template-only'
import { BellOff } from 'lucide'
import { Button, Empty, Icon } from '@ember-joinery/ember'

export interface AllClearSignature {
  Args: {
    refreshing: boolean
    onRefresh: () => void
  }
}

/** The empty state of the list, with a button that does what a pull does. */
const AllClear: TOC<AllClearSignature> = <template>
  <Empty as |empty|>
    <empty.Header>
      <empty.Media @variant="icon">
        <Icon @icon={{BellOff}} />
      </empty.Media>
      <empty.Title>No notifications</empty.Title>
      <empty.Description>New notifications show here. Pull down to look for them.</empty.Description>
    </empty.Header>
    <empty.Content>
      <Button class="h-11" disabled={{@refreshing}} {{on "click" @onRefresh}}>Refresh</Button>
    </empty.Content>
  </Empty>
</template>

export default AllClear
