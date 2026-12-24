import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import type { DocSection } from './data.ts'

const current = (id: string, currentId: string) => (id === currentId ? 'location' : undefined)

/** "On this page": a link to each heading of the article. The current heading is marked. */
const TableOfContents: TOC<{
  Args: {
    sections: DocSection[]
    /** The id of the heading that the reader is at. */
    current: string
    onPick: (id: string, event: Event) => void
  }
}> = <template>
  <p class="m-0 mb-2 text-sm font-medium">On this page</p>
  <ul class="m-0 flex list-none flex-col border-s p-0 border-border">
    {{#each @sections as |section|}}
      <li>
        <a
          href="#{{section.id}}"
          aria-current={{current section.id @current}}
          class="-ms-px block border-s border-transparent py-1 ps-3 text-sm text-muted-foreground no-underline hover:text-foreground aria-[current=location]:border-primary aria-[current=location]:font-medium aria-[current=location]:text-foreground"
          {{on "click" (fn @onPick section.id)}}
        >{{section.heading}}</a>
      </li>
    {{/each}}
  </ul>
</template>

export default TableOfContents
