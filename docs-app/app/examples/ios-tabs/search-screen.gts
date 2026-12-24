import type { TOC } from '@ember/component/template-only'
import { Input } from '@ember-joinery/ember'
import EntryList from './entry-list.gts'
import type { Entry } from './data.ts'

export interface SearchScreenSignature {
  Args: {
    query: string
    results: Entry[]
    onQuery: (query: string) => void
    /** Pushes the screen of a result. */
    onOpen: (entry: Entry, event: Event) => void
  }
}

/** The first screen of the search section: a field, and the entries that match. */
const SearchScreen: TOC<SearchScreenSignature> = <template>
  <div class="px-4 pb-3">
    <Input
      type="search"
      class="h-11"
      aria-label="Search music"
      placeholder="Mixes, albums and stations"
      @value={{@query}}
      @onValueChange={{@onQuery}}
    />
  </div>
  {{#if @results.length}}
    <EntryList @entries={{@results}} @onOpen={{@onOpen}} />
  {{else}}
    <p class="m-0 px-4 py-8 text-center text-sm text-muted-foreground">
      {{if @query "Nothing has that name." "Type a name to find it."}}
    </p>
  {{/if}}
</template>

export default SearchScreen
