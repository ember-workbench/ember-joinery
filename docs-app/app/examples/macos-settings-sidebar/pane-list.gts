import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Icon } from '@ember-joinery/ember'
import type { SettingsPane } from './data.ts'

const is = (a: string, b: string) => a === b

interface PaneListSignature {
  Args: {
    /** The panes to show: all of them, or those that the search leaves. */
    panes: SettingsPane[]
    /** The id of the current pane. */
    current: string
    /** Called with the id of a pane and the click on its link. */
    onNavigate: (id: string, event: Event) => void
  }
}

/** The sidebar: one link for each pane, with its icon on a coloured tile. */
const PaneList: TOC<PaneListSignature> = <template>
  <ul class="m-0 flex list-none flex-col gap-0.5 p-2">
    {{#each @panes key="id" as |pane|}}
      <li>
        <a
          href="#"
          aria-current={{if (is pane.id @current) "page"}}
          class="flex min-h-9 items-center gap-2 rounded-md px-2 text-sm text-sidebar-foreground no-underline hover:bg-sidebar-accent hover:text-sidebar-accent-foreground aria-[current=page]:bg-sidebar-accent aria-[current=page]:font-medium aria-[current=page]:text-sidebar-accent-foreground max-md:min-h-11"
          {{on "click" (fn @onNavigate pane.id)}}
        >
          <span
            class="flex size-6 shrink-0 items-center justify-center rounded-md text-white
              {{pane.tint}}"
          >
            <Icon @icon={{pane.icon}} class="size-4" />
          </span>
          <span class="truncate">{{pane.title}}</span>
        </a>
      </li>
    {{else}}
      <li class="px-2 py-1 text-sm text-sidebar-foreground">No pane has that name.</li>
    {{/each}}
  </ul>
</template>

export default PaneList
