import type { TOC } from '@ember/component/template-only'
import { Play, Shuffle } from 'lucide'
import { Button, Icon } from '@ember-joinery/ember'
import type { Entry } from './data.ts'

export interface EntryDetailSignature {
  Args: {
    entry: Entry
  }
}

/** The second screen of a tab: what an entry holds, and its tracks. */
const EntryDetail: TOC<EntryDetailSignature> = <template>
  <div class="flex flex-col gap-4 p-4">
    <p class="m-0 text-sm text-muted-foreground">{{@entry.note}}</p>
    <div class="grid grid-cols-2 gap-2">
      <Button class="h-11"><Icon @icon={{Play}} />Play</Button>
      <Button @variant="outline" class="h-11"><Icon @icon={{Shuffle}} />Shuffle</Button>
    </div>
  </div>
  <ol class="m-0 list-none p-0">
    {{#each @entry.lines as |line index|}}
      <li class="flex min-h-11 items-center gap-3 border-t border-border px-4 py-2 text-sm">
        <span class="w-5 text-end text-muted-foreground tabular-nums">{{number index}}</span>
        {{line}}
      </li>
    {{/each}}
  </ol>
</template>

function number(index: number): number {
  return index + 1
}

export default EntryDetail
