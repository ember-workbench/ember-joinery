import { AppShell, Button, ShellToolbarItems } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  toolbar: {
    type: 'select',
    label: 'Toolbar (the Duo rail)',
    defaultValue: 'on',
    options: ['auto', 'on', 'off'],
  },
  layout: { type: 'select', label: 'Layout', defaultValue: 'default', options: ['default', 'alt'] },
  fullscreen: { type: 'boolean', label: 'Fullscreen', defaultValue: true },
  glass: { type: 'boolean', label: 'Glass', defaultValue: true },
  scrollEdge: {
    type: 'select',
    label: 'Scroll edge',
    defaultValue: 'soft',
    options: ['hard', 'soft', 'none'],
  },
  aside: { type: 'boolean', label: 'Aside', defaultValue: false },
  footer: { type: 'boolean', label: 'Footer', defaultValue: true },
})

export const story = {
  name: 'Joinery/App Shell',
  parameters: { layout: 'fullscreen' },
  props,
}

const rows = Array.from({ length: 40 }, (_, index) => ({
  name: `Order #${1042 - index}`,
  hue: (index * 37) % 360,
}))

const material = (glass: boolean) => (glass ? 'glass' : 'opaque')
const swatch = (hue: number) =>
  `padding: 0.75rem 1rem; border-radius: 0.5rem; font-size: 0.875rem; color: black; background: oklch(0.8 0.12 ${hue})`

export const template = <template>
  <AppShell
    @toolbar={{story.props.toolbar}}
    @layout={{story.props.layout}}
    @fullscreen={{story.props.fullscreen}}
    data-jn-material={{material story.props.glass}}
    as |shell|
  >
    <shell.Header
      @scrollEdge={{story.props.scrollEdge}}
      style="padding-inline: 1rem; font-size: 0.875rem; font-weight: 600"
    >Acme</shell.Header>
    <shell.Sidebar
      style="width: 12rem; padding: 1rem; font-size: 0.875rem; border-inline-end: 1px solid var(--border)"
    >
      <a href="#orders" aria-current="page" style="color: inherit">Orders</a>
    </shell.Sidebar>
    <shell.Main>
      <h1 style="margin: 1rem; font-size: 1.25rem; font-weight: 600">Orders</h1>
      <ShellToolbarItems><Button>New order</Button></ShellToolbarItems>
      <ul style="display: grid; gap: 0.5rem; margin: 0; padding: 1rem; list-style: none">
        {{#each rows as |row|}}
          <li style={{swatch row.hue}}>{{row.name}}</li>
        {{/each}}
      </ul>
    </shell.Main>
    {{#if story.props.aside}}
      <shell.Aside
        style="width: 12rem; padding: 1rem; font-size: 0.875rem; border-inline-start: 1px solid var(--border)"
      >Activity</shell.Aside>
    {{/if}}
    {{#if story.props.footer}}
      <shell.Footer
        @scrollEdge={{story.props.scrollEdge}}
        style="padding-inline: 1rem; font-size: 0.75rem"
      >40 orders</shell.Footer>
    {{/if}}
  </AppShell>
</template>
