import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Layers } from 'lucide'
import { Icon } from '@ember-joinery/ember'
import UserMenu from './user-menu.gts'
import { PRODUCT, SECTIONS } from './data.ts'

const current = (id: string, section: string) => (id === section ? 'page' : undefined)

export interface SiteHeaderSignature {
  Args: {
    /** The id of the section that shows. */
    section: string
    /** Shows a section. It gets the click, to stop the link. */
    onSection: (id: string, event?: Event) => void
  }
}

/** The content of the shell's header: the product name, the level-1 sections and the user menu. */
const SiteHeader: TOC<SiteHeaderSignature> = <template>
  <a
    href="#"
    class="flex items-center gap-2 rounded-md px-1 text-sm font-semibold text-foreground no-underline"
    {{on "click" (fn @onSection "projects")}}
  >
    <Icon @icon={{Layers}} class="size-4" />
    {{PRODUCT}}
  </a>
  <nav aria-label="Sections" class="ms-4 flex min-w-0 flex-1 items-center gap-1">
    {{#each SECTIONS as |section|}}
      <a
        href="#"
        aria-current={{current section.id @section}}
        class="rounded-md px-3 py-1.5 text-sm text-foreground no-underline hover:bg-accent aria-[current=page]:bg-accent aria-[current=page]:font-medium"
        {{on "click" (fn @onSection section.id)}}
      >{{section.title}}</a>
    {{/each}}
  </nav>
  <UserMenu />
</template>

export default SiteHeader
