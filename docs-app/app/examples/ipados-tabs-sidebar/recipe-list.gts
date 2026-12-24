import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { ChevronRight, CookingPot } from 'lucide'
import { Empty, Icon } from '@ember-joinery/ember'
import type { Recipe } from './data.ts'

export interface RecipeListSignature {
  Args: {
    recipes: Recipe[]
    /** The text of the empty state. */
    empty?: string
    /** Opens a recipe. It gets the click, to stop the link. */
    onOpen: (recipe: Recipe, event: Event) => void
  }
}

/** The first screen of a section: its recipes, or an empty state. */
const RecipeList: TOC<RecipeListSignature> = <template>
  {{#if @recipes.length}}
    <ul class="m-0 list-none divide-y rounded-xl border p-0 border-border divide-border">
      {{#each @recipes as |recipe|}}
        <li>
          <a
            href="#"
            data-recipe={{recipe.name}}
            class="flex min-h-14 items-center gap-3 px-4 py-2 text-sm text-foreground no-underline outline-none hover:bg-accent focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-inset"
            {{on "click" (fn @onOpen recipe)}}
          >
            <span class="min-w-0 flex-1">
              <span class="block truncate font-medium">{{recipe.name}}</span>
              <span class="block text-xs">{{recipe.minutes}} min · serves {{recipe.serves}}</span>
            </span>
            <Icon @icon={{ChevronRight}} class="jn-rtl-flip size-4 shrink-0" />
          </a>
        </li>
      {{/each}}
    </ul>
  {{else}}
    <Empty class="min-h-80 border border-dashed" as |e|>
      <e.Header>
        <e.Media @variant="icon">
          <Icon @icon={{CookingPot}} />
        </e.Media>
        <e.Title>Nothing here</e.Title>
        <e.Description>{{@empty}}</e.Description>
      </e.Header>
    </Empty>
  {{/if}}
</template>

export default RecipeList
