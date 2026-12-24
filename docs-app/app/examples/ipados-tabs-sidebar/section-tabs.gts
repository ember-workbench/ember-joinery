import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Icon, TabBar, type TabBarPlacement } from '@ember-joinery/ember'
import { SECTIONS, tabOf, type Screen } from './data.ts'

const isCurrent = (section: Screen, shown: Screen) => section.id === tabOf(shown)

export interface SectionTabsSignature {
  Args: {
    /** `top` is a capsule for a tablet. `bottom` is the bar of a phone. */
    placement: TabBarPlacement
    /** The screen that shows. */
    current: Screen
    /** Shows a section. It gets the click, to stop the link. */
    onNavigate: (screen: Screen, event: Event) => void
  }
  Element: HTMLElement
}

/** The tab bar: one item for each top-level section. */
const SectionTabs: TOC<SectionTabsSignature> = <template>
  <TabBar @label="Sections" @placement={{@placement}} ...attributes as |bar|>
    {{#each SECTIONS as |entry|}}
      <bar.Item
        @href="#"
        @current={{isCurrent entry @current}}
        {{on "click" (fn @onNavigate entry)}}
      >
        <Icon @icon={{entry.icon}} /><span>{{entry.title}}</span>
      </bar.Item>
    {{/each}}
  </TabBar>
</template>

export default SectionTabs
