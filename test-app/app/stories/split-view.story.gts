import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import {
  Button,
  ShellToolbarItems,
  SplitView,
  type SplitViewColumn,
  type SplitViewLayout,
  type SplitViewVisibility,
} from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  toolbar: {
    type: 'select',
    label: 'Toolbar (the Duo rail)',
    defaultValue: 'off',
    options: ['auto', 'on', 'off'],
  },
  visibility: {
    type: 'select',
    label: 'Visibility',
    defaultValue: 'all',
    options: ['all', 'double-column', 'detail-only'],
  },
  mode: {
    type: 'select',
    label: 'Mode',
    defaultValue: 'tile',
    options: ['tile', 'overlay', 'displace'],
  },
  resizable: { type: 'boolean', label: 'Resizable', defaultValue: true },
  material: { type: 'boolean', label: 'Material sidebar', defaultValue: false },
  compactBreakpoint: {
    type: 'number',
    label: 'Compact breakpoint',
    defaultValue: 768,
    min: 0,
    max: 1600,
    step: 16,
  },
  expandedBreakpoint: {
    type: 'number',
    label: 'Expanded breakpoint (the same as the compact one: no medium layout)',
    defaultValue: 768,
    min: 0,
    max: 1600,
    step: 16,
  },
  compactMode: {
    type: 'select',
    label: 'Compact mode',
    defaultValue: 'stack',
    options: ['stack', 'overlay'],
  },
})

export const story = {
  name: 'Joinery/SplitView',
  props,
  actions: createStoryActions({
    onVisibilityChange: (visibility: SplitViewVisibility) => {
      props.visibility = visibility
      return `visibility: ${visibility}`
    },
    onCompactColumnChange: (column: SplitViewColumn) => `compact column: ${column}`,
    onLayoutChange: (layout: SplitViewLayout) => `layout: ${layout}`,
  }),
}

const bar =
  'display: flex; align-items: center; gap: 0.5rem; padding: 0.5rem; border-bottom: 1px solid var(--border); font-weight: 600;'
const body = 'padding: 1rem;'

export const template = <template>
  <SplitView
    @toolbar={{story.props.toolbar}}
    @visibility={{story.props.visibility}}
    @onVisibilityChange={{story.actions.onVisibilityChange}}
    @onCompactColumnChange={{story.actions.onCompactColumnChange}}
    @mode={{story.props.mode}}
    @resizable={{story.props.resizable}}
    @compactBreakpoint={{story.props.compactBreakpoint}}
    @expandedBreakpoint={{story.props.expandedBreakpoint}}
    @compactMode={{story.props.compactMode}}
    @onLayoutChange={{story.actions.onLayoutChange}}
    @cookieName={{false}}
    style="height: 24rem; border: 1px solid var(--border); border-radius: var(--radius);"
    as |view|
  >
    <view.Sidebar @label="Mailboxes" @material={{story.props.material}}>
      <div style={{body}}>
        <button type="button" {{on "click" (fn view.showColumn "content")}}>Inbox</button>
      </div>
    </view.Sidebar>
    <view.Content @label="Messages">
      <div style={{bar}}><view.SidebarToggle /><view.BackButton />Inbox</div>
      <div style={{body}}>
        <button type="button" {{on "click" (fn view.showColumn "detail")}}>Launch plan</button>
      </div>
    </view.Content>
    <view.Detail @label="Message">
      <ShellToolbarItems><Button>Reply</Button></ShellToolbarItems>
      <div style={{bar}}><view.BackButton />Launch plan</div>
      <div style={{body}}>The launch is on Tuesday.</div>
    </view.Detail>
  </SplitView>
</template>
