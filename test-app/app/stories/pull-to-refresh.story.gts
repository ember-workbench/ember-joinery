import { on } from '@ember/modifier'
import { Button, PullToRefresh } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  threshold: { type: 'number', label: 'Threshold (px)', defaultValue: 64, min: 16, max: 200 },
  disabled: { type: 'boolean', label: 'Disabled', defaultValue: false },
  refreshingLabel: { type: 'string', label: 'Refreshing label', defaultValue: 'Refreshing' },
  updatedLabel: { type: 'string', label: 'Updated label', defaultValue: 'Updated' },
})

export const story = {
  name: 'Joinery/PullToRefresh',
  props,
  actions: createStoryActions({
    onRefresh: () => 'refresh',
  }),
}

const LINES = ['Message 3', 'Message 2', 'Message 1']

export const template = <template>
  <PullToRefresh
    @onRefresh={{story.actions.onRefresh}}
    @threshold={{story.props.threshold}}
    @disabled={{story.props.disabled}}
    @refreshingLabel={{story.props.refreshingLabel}}
    @updatedLabel={{story.props.updatedLabel}}
    style="width: 320px; height: 240px; border: 1px solid var(--border); border-radius: 0.75rem;"
    as |pull|
  >
    <div
      style="display: flex; justify-content: space-between; align-items: center; padding: 0.75rem;"
    >
      <strong>Inbox</strong>
      <Button
        @variant="outline"
        @size="sm"
        disabled={{pull.isRefreshing}}
        {{on "click" pull.refresh}}
      >
        Refresh
      </Button>
    </div>
    {{#each LINES as |line|}}
      <div style="padding: 0.75rem; border-top: 1px solid var(--border);">{{line}}</div>
    {{/each}}
  </PullToRefresh>
</template>
