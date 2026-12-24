import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { ChevronRight } from 'lucide'
import { Icon } from '@ember-joinery/ember'
import type { SubPage } from './data.ts'

const current = (id: string, page: string | undefined) => (id === page ? 'page' : undefined)

export interface SectionNavSignature {
  Args: {
    /** The level-2 pages of the section that shows. */
    pages: SubPage[]
    /** The id of the page that shows. A phone's list has no current page. */
    current?: string
    /** Whether each link ends in a chevron, as a row that opens a screen. */
    chevron?: boolean
    /** Shows a page. It gets the click, to stop the link. */
    onPage: (id: string, event?: Event) => void
  }
}

/**
 * The level-2 links of one section. The desktop layout shows them in the sidebar. The phone
 * layout shows them as the first screen of each tab.
 */
const SectionNav: TOC<SectionNavSignature> = <template>
  <ul class="m-0 flex list-none flex-col gap-1 p-2">
    {{#each @pages as |item|}}
      <li>
        <a
          href="#"
          aria-current={{current item.id @current}}
          class="flex min-h-9 items-center rounded-md px-3 text-sm text-foreground no-underline hover:bg-accent aria-[current=page]:bg-accent aria-[current=page]:font-medium max-md:min-h-11"
          {{on "click" (fn @onPage item.id)}}
        >
          {{item.title}}
          {{#if @chevron}}
            <Icon @icon={{ChevronRight}} class="jn-rtl-flip ms-auto size-4" />
          {{/if}}
        </a>
      </li>
    {{/each}}
  </ul>
</template>

export default SectionNav
