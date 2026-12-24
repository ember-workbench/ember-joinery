import type { TOC } from '@ember/component/template-only'
import NoticeRow from './notice-row.gts'
import type { Notice, NoticeSection as Section } from './data.ts'

export interface NoticeSectionSignature {
  Args: {
    section: Section
    onToggleRead: (notice: Notice) => void
    onDelete: (notice: Notice) => void
  }
}

/**
 * A part of the list. Its header sticks below the navigation bar while its rows scroll: 2.75rem
 * is the height of the bar.
 */
const NoticeSection: TOC<NoticeSectionSignature> = <template>
  <section aria-label={{@section.title}}>
    <h2
      class="sticky top-[calc(2.75rem+var(--jn-safe-top))] z-10 m-0 border-b border-border bg-background px-4 py-1.5 text-sm font-semibold"
    >{{@section.title}}</h2>
    <ul class="m-0 list-none p-0">
      {{#each @section.notices key="id" as |notice|}}
        <li class="border-b border-border">
          <NoticeRow @notice={{notice}} @onToggleRead={{@onToggleRead}} @onDelete={{@onDelete}} />
        </li>
      {{/each}}
    </ul>
  </section>
</template>

export default NoticeSection
