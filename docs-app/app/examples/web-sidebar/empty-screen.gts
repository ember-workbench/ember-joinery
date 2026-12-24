import type { TOC } from '@ember/component/template-only'
import { Inbox } from 'lucide'
import { Empty, Icon } from '@ember-joinery/ember'

/** A screen that has no content yet: an empty state. */
const EmptyScreen: TOC<{ Args: { title: string; description: string } }> = <template>
  <Empty class="min-h-80 border border-dashed" as |e|>
    <e.Header>
      <e.Media @variant="icon">
        <Icon @icon={{Inbox}} />
      </e.Media>
      <e.Title>{{@title}}</e.Title>
      <e.Description>{{@description}}</e.Description>
    </e.Header>
  </Empty>
</template>

export default EmptyScreen
