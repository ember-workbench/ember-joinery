import { House, Inbox, Play, Settings } from 'lucide'
import { Icon, TabBar } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  variant: { type: 'select', label: 'Variant', defaultValue: 'bar', options: ['bar', 'floating'] },
  placement: {
    type: 'select',
    label: 'Placement',
    defaultValue: 'bottom',
    options: ['bottom', 'top'],
  },
  minimized: { type: 'boolean', label: 'Minimized', defaultValue: false },
  label: { type: 'string', label: 'Label', defaultValue: 'Tabs' },
  badge: { type: 'number', label: 'Inbox badge', defaultValue: 3, min: 0, max: 99 },
  search: { type: 'boolean', label: 'Search', defaultValue: true },
  accessory: { type: 'boolean', label: 'Accessory', defaultValue: false },
})

export const story = {
  name: 'Joinery/TabBar',
  props,
  actions: createStoryActions({
    onMinimizedChange: (minimized: boolean) => {
      props.minimized = minimized
      return `minimized: ${minimized}`
    },
  }),
}

export const template = <template>
  <div style="width: 390px; max-width: 100%; padding-top: 4rem; background: var(--muted);">
    <TabBar
      @variant={{story.props.variant}}
      @placement={{story.props.placement}}
      @minimized={{story.props.minimized}}
      @onMinimizedChange={{story.actions.onMinimizedChange}}
      @label={{story.props.label}}
      as |bar|
    >
      {{#if story.props.accessory}}
        <bar.Accessory><Icon @icon={{Play}} @size={{16}} /> Now playing</bar.Accessory>
      {{/if}}
      <bar.Item @href="#home" @current={{true}}><Icon @icon={{House}} /><span>Home</span></bar.Item>
      <bar.Item @href="#inbox" @badge={{story.props.badge}}>
        <Icon @icon={{Inbox}} /><span>Inbox</span>
      </bar.Item>
      <bar.Item @href="#settings"><Icon @icon={{Settings}} /><span>Settings</span></bar.Item>
      {{#if story.props.search}}
        <bar.Search @href="#search" />
      {{/if}}
    </TabBar>
  </div>
</template>
