import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { ChevronRight } from 'lucide'
import { Button, Collapsible, Icon } from '@ember-joinery/ember'
import { GROUPS, pagesIn } from './data.ts'

const current = (id: string, currentId: string) => (id === currentId ? 'page' : undefined)

/**
 * The tree of sections: each group opens and closes, and each page is a link. The sidebar
 * shows it in a wide window, and the sheet shows the same tree on a phone.
 */
const DocsTree: TOC<{
  Args: {
    /** The id of the page that shows. */
    current: string
    onPick: (id: string, event: Event) => void
  }
}> = <template>
  <div class="flex flex-col gap-2">
    {{#each GROUPS as |group|}}
      <Collapsible @defaultOpen={{true}} as |c|>
        <Button
          @variant="ghost"
          @size="sm"
          class="group w-full justify-between max-lg:h-11"
          {{c.trigger}}
        >
          {{group}}
          <Icon
            @icon={{ChevronRight}}
            class="jn-rtl-flip transition-transform group-data-[state=open]:rotate-90"
          />
        </Button>
        <c.Content>
          <ul class="m-0 flex list-none flex-col gap-0.5 py-1 ps-2">
            {{#each (pagesIn group) as |page|}}
              <li>
                <a
                  href="#"
                  aria-current={{current page.id @current}}
                  class="flex min-h-8 items-center rounded-md border-s-2 border-transparent px-3 text-sm text-foreground no-underline hover:bg-accent aria-[current=page]:border-primary aria-[current=page]:font-medium max-lg:min-h-11"
                  {{on "click" (fn @onPick page.id)}}
                >{{page.title}}</a>
              </li>
            {{/each}}
          </ul>
        </c.Content>
      </Collapsible>
    {{/each}}
  </div>
</template>

export default DocsTree
