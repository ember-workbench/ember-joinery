import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Icon } from '@ember-joinery/ember'
import type { FolderGroup, NoteFolder } from './data.ts'

const is = (a: string, b: string) => a === b

interface FolderLinkSignature {
  Args: {
    folder: NoteFolder
    current: string
    onNavigate: (id: string, event: Event) => void
  }
}

/** One link of the list. It is 44px high on a phone. */
const FolderLink: TOC<FolderLinkSignature> = <template>
  <a
    href="#"
    aria-current={{if (is @folder.id @current) "page"}}
    class="flex min-h-8 items-center gap-2 rounded-md px-2 text-sm text-sidebar-foreground no-underline hover:bg-sidebar-accent hover:text-sidebar-accent-foreground aria-[current=page]:bg-sidebar-accent aria-[current=page]:font-medium aria-[current=page]:text-sidebar-accent-foreground max-md:min-h-11"
    {{on "click" (fn @onNavigate @folder.id)}}
  >
    <Icon @icon={{@folder.icon}} class="size-4 shrink-0" />
    <span class="truncate">{{@folder.title}}</span>
  </a>
</template>

interface SourceListSignature {
  Args: {
    /** The sections to show: all of them, or those that the filter leaves. */
    groups: FolderGroup[]
    /** The id of the current folder. */
    current: string
    /** Called with the id of a folder and the click on its link. */
    onNavigate: (id: string, event: Event) => void
  }
}

/** The source list: sections of folders, two levels deep at most. */
const SourceList: TOC<SourceListSignature> = <template>
  <div class="flex flex-col gap-4 p-2">
    {{#each @groups key="id" as |group|}}
      <div>
        <p
          id="macos-sidebar-group-{{group.id}}"
          data-group-label
          class="px-2 pb-1 text-xs font-medium text-sidebar-foreground/70"
        >{{group.label}}</p>
        <ul
          aria-labelledby="macos-sidebar-group-{{group.id}}"
          class="m-0 flex list-none flex-col gap-0.5 p-0"
        >
          {{#each group.folders key="id" as |folder|}}
            <li>
              <FolderLink @folder={{folder}} @current={{@current}} @onNavigate={{@onNavigate}} />
              {{#if folder.children.length}}
                <ul class="m-0 flex list-none flex-col gap-0.5 p-0 ps-6 pt-0.5">
                  {{#each folder.children key="id" as |child|}}
                    <li>
                      <FolderLink
                        @folder={{child}}
                        @current={{@current}}
                        @onNavigate={{@onNavigate}}
                      />
                    </li>
                  {{/each}}
                </ul>
              {{/if}}
            </li>
          {{/each}}
        </ul>
      </div>
    {{else}}
      <p class="px-2 text-sm text-sidebar-foreground">No folder has that name.</p>
    {{/each}}
  </div>
</template>

export default SourceList
