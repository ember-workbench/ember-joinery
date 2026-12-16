import { Button, Inspector, ShellToolbarItems, type InspectorLayout } from '@ember-joinery/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  toolbar: {
    type: 'select',
    label: 'Toolbar (the Duo rail)',
    defaultValue: 'off',
    options: ['auto', 'on', 'off'],
  },
  open: { type: 'boolean', label: 'Open', defaultValue: true },
  resizable: { type: 'boolean', label: 'Resizable', defaultValue: false },
  material: { type: 'boolean', label: 'Material', defaultValue: false },
  compactSide: {
    type: 'select',
    label: 'Compact side',
    defaultValue: 'bottom',
    options: ['bottom', 'right'],
  },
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
})

export const story = {
  name: 'Joinery/Inspector',
  props,
  actions: createStoryActions({
    onOpenChange: (open: boolean) => {
      props.open = open
      return `open: ${open}`
    },
    onLayoutChange: (layout: InspectorLayout) => `layout: ${layout}`,
  }),
}

const bar =
  'display: flex; align-items: center; justify-content: space-between; padding: 0.5rem 0.5rem 0.5rem 1rem; border-bottom: 1px solid var(--border); font-weight: 600;'

export const template = <template>
  <Inspector
    @toolbar={{story.props.toolbar}}
    @open={{story.props.open}}
    @onOpenChange={{story.actions.onOpenChange}}
    @resizable={{story.props.resizable}}
    @compactSide={{story.props.compactSide}}
    @compactBreakpoint={{story.props.compactBreakpoint}}
    @expandedBreakpoint={{story.props.expandedBreakpoint}}
    @onLayoutChange={{story.actions.onLayoutChange}}
    @keyboardShortcut="i"
    @cookieName={{false}}
    style="height: 24rem; border: 1px solid var(--border); border-radius: var(--radius);"
    as |inspector|
  >
    <inspector.Content>
      <ShellToolbarItems><Button>Crop</Button></ShellToolbarItems>
      <div style={{bar}}>Quarterly report <inspector.Trigger /></div>
      <div style="padding: 1rem;">Ctrl+Alt+I (⌘⌥I) opens and closes the inspector.</div>
    </inspector.Content>
    <inspector.Pane @material={{story.props.material}} as |pane|>
      <pane.Header><pane.Title>Document</pane.Title></pane.Header>
      <pane.Body>12 pages, 3,480 words.</pane.Body>
    </inspector.Pane>
  </Inspector>
</template>
