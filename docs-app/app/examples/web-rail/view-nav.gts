import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { ChevronRight } from 'lucide'
import { Icon } from '@ember-joinery/ember'
import type { RailApp } from './data.ts'

const current = (id: string, view: string | undefined) => (id === view ? 'page' : undefined)

export interface ViewNavSignature {
  Args: {
    /** The app that shows. */
    app: RailApp
    /** The id of the view that shows. A phone's list has no current view. */
    current?: string
    /** Whether each link ends in a chevron, as a row that opens a screen. */
    chevron?: boolean
    /** Shows a view. It gets the click, to stop the link. */
    onView: (id: string, event?: Event) => void
  }
  Element: HTMLUListElement
}

/**
 * The second tier: the views of one app. The desktop layout shows it beside the rail. The phone
 * layout shows it as the first screen of each tab.
 */
const ViewNav: TOC<ViewNavSignature> = <template>
  <ul aria-label={{@app.title}} class="m-0 flex list-none flex-col gap-1 p-2" ...attributes>
    {{#each @app.views as |view|}}
      <li>
        <a
          href="#"
          aria-current={{current view.id @current}}
          class="flex min-h-9 items-center gap-2 rounded-md px-3 text-sm text-foreground no-underline hover:bg-accent aria-[current=page]:bg-accent aria-[current=page]:font-medium max-md:min-h-11"
          {{on "click" (fn @onView view.id)}}
        >
          <Icon @icon={{view.icon}} class="size-4" />
          <span class="flex-1">{{view.title}}</span>
          <span class="text-xs tabular-nums">{{view.rows.length}}</span>
          {{#if @chevron}}
            <Icon @icon={{ChevronRight}} class="jn-rtl-flip size-4" />
          {{/if}}
        </a>
      </li>
    {{/each}}
  </ul>
</template>

export default ViewNav
