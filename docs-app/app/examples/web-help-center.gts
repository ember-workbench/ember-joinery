import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { LifeBuoy } from 'lucide'
import { AppShell, Button, Icon, ShellToolbarItems } from '@ember-joinery/ember'
import CategoryPage from './web-help-center/category-page.gts'
import HelpHome from './web-help-center/help-home.gts'
import { search, type Category } from './web-help-center/data.ts'

export default class WebHelpCenter extends Component {
  /** The category that shows. Without one, the home screen shows. In an app, this is a route. */
  @tracked category: Category | undefined
  @tracked query = ''

  get results(): string[] {
    return search(this.query)
  }

  setQuery = (query: string): void => {
    this.query = query
  }

  show = (category: Category, event: Event): void => {
    event.preventDefault()
    this.category = category
  }

  home = (event: Event): void => {
    event.preventDefault()
    this.category = undefined
  }

  <template>
    <AppShell as |shell|>
      <shell.Header class="justify-between gap-4 px-4">
        <span class="flex items-center gap-2 text-sm font-semibold" data-help-product>
          <Icon @icon={{LifeBuoy}} class="size-4" />
          Fernbank Help
        </span>
        {{! With a rail, the main action goes to it. }}
        <ShellToolbarItems>
          <Button @size="sm" class="max-md:h-11">Contact support</Button>
        </ShellToolbarItems>
      </shell.Header>
      <shell.Main>
        {{#if this.category}}
          <CategoryPage @category={{this.category}} @onHome={{this.home}} />
        {{else}}
          <HelpHome
            @query={{this.query}}
            @onQuery={{this.setQuery}}
            @results={{this.results}}
            @onCategory={{this.show}}
          />
        {{/if}}
      </shell.Main>
      {{! A plain footer: it is content, so it is not sticky and it is not a material. }}
      <shell.Footer
        @material={{false}}
        @scrollEdge="none"
        class="static h-auto flex-wrap justify-between gap-x-6 gap-y-2 border-t border-border px-4 pt-4 pb-[calc(var(--jn-safe-bottom)+1rem)] text-sm"
      >
        <span>© 2026 Fernbank</span>
        <span class="flex gap-4">
          <a
            href="#"
            class="inline-flex min-h-11 items-center text-foreground underline-offset-4 hover:underline"
          >Status</a>
          <a
            href="#"
            class="inline-flex min-h-11 items-center text-foreground underline-offset-4 hover:underline"
          >Privacy</a>
          <a
            href="#"
            class="inline-flex min-h-11 items-center text-foreground underline-offset-4 hover:underline"
          >Terms</a>
        </span>
      </shell.Footer>
    </AppShell>
  </template>
}
