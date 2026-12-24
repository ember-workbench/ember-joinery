import type { TOC } from '@ember/component/template-only'
import type { Recipe } from './data.ts'

/** The second screen of a section: the ingredients and the steps of a recipe. */
const RecipeDetail: TOC<{ Args: { recipe: Recipe } }> = <template>
  <div class="flex max-w-2xl flex-col gap-6 text-sm">
    <section aria-labelledby="recipe-ingredients">
      <h2 id="recipe-ingredients" class="m-0 mb-2 text-base font-semibold">Ingredients</h2>
      <ul class="m-0 list-none divide-y rounded-xl border p-0 border-border divide-border">
        {{#each @recipe.ingredients as |ingredient|}}
          <li class="flex min-h-11 items-center px-4">{{ingredient}}</li>
        {{/each}}
      </ul>
    </section>
    <section aria-labelledby="recipe-steps">
      <h2 id="recipe-steps" class="m-0 mb-2 text-base font-semibold">Steps</h2>
      <ol class="m-0 flex list-decimal flex-col gap-2 ps-5">
        {{#each @recipe.steps as |step|}}
          <li>{{step}}</li>
        {{/each}}
      </ol>
    </section>
  </div>
</template>

export default RecipeDetail
