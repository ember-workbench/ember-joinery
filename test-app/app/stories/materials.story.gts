import { createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  mode: {
    type: 'select',
    label: 'data-jn-material',
    defaultValue: 'glass',
    options: ['glass', 'opaque'],
  },
  material: {
    type: 'select',
    label: 'data-material',
    defaultValue: 'regular',
    options: ['ultrathin', 'thin', 'regular', 'thick', 'bar', 'sidebar', 'sheet', 'popover', 'hud'],
  },
  scrollEdge: {
    type: 'select',
    label: 'data-scroll-edge',
    defaultValue: 'soft',
    options: ['soft', 'hard'],
  },
  reduced: { type: 'boolean', label: 'data-jn-transparency="reduced"', defaultValue: false },
  dark: { type: 'boolean', label: 'Dark', defaultValue: false },
})

export const story = {
  name: 'Joinery/Materials',
  props,
}

const stripes = Array.from({ length: 12 }, (_, index) => (index * 30) % 360)
const stripe = (hue: number) => `height: 3rem; background: oklch(0.72 0.18 ${hue})`
const transparency = (reduced: boolean) => (reduced ? 'reduced' : undefined)
const scheme = (dark: boolean) => (dark ? 'dark' : undefined)

export const template = <template>
  <div
    class={{scheme story.props.dark}}
    data-jn-material={{story.props.mode}}
    data-jn-transparency={{transparency story.props.reduced}}
    style="position: relative; width: 100%; height: 20rem; overflow: auto; border-radius: 0.75rem; color: var(--foreground)"
    tabindex="0"
    role="group"
    aria-label="A material over a scrolling backdrop"
  >
    <div
      class="jn-material"
      data-material={{story.props.material}}
      data-scroll-edge={{story.props.scrollEdge}}
      style="position: sticky; top: 0; z-index: 1; padding: 1rem; font-size: 0.875rem; font-weight: 600"
    >{{story.props.material}}</div>
    {{#each stripes as |hue|}}
      <div style={{stripe hue}}></div>
    {{/each}}
  </div>
</template>
