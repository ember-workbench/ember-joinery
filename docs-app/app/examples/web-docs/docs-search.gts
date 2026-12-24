import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { FileText } from 'lucide'
import { Command, CommandDialog, Icon } from '@ember-joinery/ember'
import { GROUPS, pagesIn } from './data.ts'

/** The search: a command menu in a dialog, with each page in its group. `mod+k` opens it. */
const DocsSearch: TOC<{
  Args: {
    open: boolean
    onOpenChange: (open: boolean) => void
    /** Called with the id of the page that the user picks. */
    onOpen: (id: string) => void
  }
}> = <template>
  <CommandDialog
    @open={{@open}}
    @onOpenChange={{@onOpenChange}}
    @hotkey="mod+k"
    @title="Search the documentation"
    @description="Type the name of a page."
  >
    <Command as |c|>
      <c.Input placeholder="Search the documentation..." />
      <c.List>
        <c.Empty>No page has that name.</c.Empty>
        {{#each GROUPS as |group|}}
          <c.Group @heading={{group}}>
            {{#each (pagesIn group) as |page|}}
              <c.Item @value={{page.title}} @onSelect={{fn @onOpen page.id}}>
                <Icon @icon={{FileText}} />
                <span>{{page.title}}</span>
              </c.Item>
            {{/each}}
          </c.Group>
        {{/each}}
      </c.List>
    </Command>
  </CommandDialog>
</template>

export default DocsSearch
