import type { TOC } from '@ember/component/template-only'
import { NotebookPen } from 'lucide'
import { Empty, Icon } from '@ember-joinery/ember'
import type { Note } from './data.ts'

interface NoteListSignature {
  Args: {
    notes: Note[]
  }
}

/** The content area: the notes of the current folder, or an empty state. */
const NoteList: TOC<NoteListSignature> = <template>
  {{#if @notes.length}}
    <ul class="m-0 grid list-none gap-3 p-4 md:grid-cols-2 xl:grid-cols-3">
      {{#each @notes key="id" as |note|}}
        <li>
          <article
            class="flex h-full flex-col gap-1 rounded-lg border bg-card p-4 text-card-foreground border-border box-border"
          >
            <h2 class="m-0 text-sm font-medium">{{note.title}}</h2>
            <p class="m-0 text-sm text-muted-foreground">{{note.excerpt}}</p>
            <p class="m-0 mt-auto pt-2 text-xs text-muted-foreground">{{note.date}}</p>
          </article>
        </li>
      {{/each}}
    </ul>
  {{else}}
    <Empty class="m-4" as |e|>
      <e.Header>
        <e.Media @variant="icon">
          <Icon @icon={{NotebookPen}} />
        </e.Media>
        <e.Title>No notes</e.Title>
        <e.Description>This folder has no notes yet.</e.Description>
      </e.Header>
    </Empty>
  {{/if}}
</template>

export default NoteList
