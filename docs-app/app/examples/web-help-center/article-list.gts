import type { TOC } from '@ember/component/template-only'
import { ChevronRight } from 'lucide'
import { Icon } from '@ember-joinery/ember'

/** A list of articles, each a link with a row that is a touch target. */
const ArticleList: TOC<{
  Args: { articles: string[] }
  Element: HTMLUListElement
}> = <template>
  <ul
    class="m-0 flex list-none flex-col divide-y rounded-lg border p-0 border-border divide-border"
    ...attributes
  >
    {{#each @articles as |title|}}
      <li>
        <a
          href="#"
          class="flex min-h-11 items-center justify-between gap-3 px-4 py-2 text-sm text-foreground no-underline hover:bg-accent"
        >
          {{title}}
          <Icon @icon={{ChevronRight}} class="jn-rtl-flip size-4 shrink-0" />
        </a>
      </li>
    {{/each}}
  </ul>
</template>

export default ArticleList
