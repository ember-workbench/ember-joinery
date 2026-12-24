import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Icon, Tooltip } from '@ember-joinery/ember'
import { APPS } from './data.ts'

const current = (id: string, app: string) => (id === app ? 'page' : undefined)

export interface AppRailSignature {
  Args: {
    /** The id of the app that shows. */
    app: string
    /** Shows an app. It gets the click, to stop the link. */
    onApp: (id: string, event?: Event) => void
  }
}

/** The first tier: a narrow column of icon links, one for each app. A tooltip names each. */
const AppRail: TOC<AppRailSignature> = <template>
  <ul
    aria-label="Apps"
    class="m-0 flex w-14 list-none flex-col items-center gap-1 border-e border-border p-2"
  >
    {{#each APPS as |app|}}
      <li>
        <Tooltip as |tip|>
          <a
            href="#"
            aria-current={{current app.id @app}}
            class="flex size-10 items-center justify-center rounded-md text-foreground no-underline hover:bg-accent aria-[current=page]:bg-primary aria-[current=page]:text-primary-foreground"
            {{on "click" (fn @onApp app.id)}}
            {{tip.trigger}}
          >
            <Icon @icon={{app.icon}} class="size-5" />
            <span class="sr-only">{{app.title}}</span>
          </a>
          <tip.Content @side="right">{{app.title}}</tip.Content>
        </Tooltip>
      </li>
    {{/each}}
  </ul>
</template>

export default AppRail
