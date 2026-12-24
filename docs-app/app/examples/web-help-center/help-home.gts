import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Accordion, Icon, Input, Item } from '@ember-joinery/ember'
import ArticleList from './article-list.gts'
import { CATEGORIES, POPULAR, QUESTIONS, type Category } from './data.ts'

/**
 * The home screen: the search, the categories, the popular articles and the questions. While
 * the search has text, the results stand in for the categories and the popular articles.
 */
const HelpHome: TOC<{
  Args: {
    query: string
    onQuery: (query: string) => void
    /** The articles that match the query. */
    results: string[]
    onCategory: (category: Category, event: Event) => void
  }
}> = <template>
  <section class="bg-muted px-4 py-12 text-center md:py-20">
    <h1 class="m-0 text-3xl font-semibold tracking-tight md:text-4xl">How can we help?</h1>
    <p class="mx-auto mt-2 mb-6 max-w-md">Search the articles, or pick a category.</p>
    <Input
      type="search"
      aria-label="Search the help center"
      placeholder="Search for an article..."
      class="mx-auto h-12 max-w-xl bg-background px-4 text-base"
      @value={{@query}}
      @onValueChange={{@onQuery}}
    />
  </section>

  <div class="mx-auto flex w-full max-w-5xl flex-col gap-12 px-4 py-10 box-border">
    {{#if @query}}
      <section aria-labelledby="help-results-title">
        <h2 id="help-results-title" class="m-0 mb-4 text-xl font-semibold">Results</h2>
        <div aria-live="polite" data-help-results>
          {{#if @results.length}}
            <ArticleList @articles={{@results}} />
          {{else}}
            <p class="m-0 text-sm">No article matches “{{@query}}”.</p>
          {{/if}}
        </div>
      </section>
    {{else}}
      <nav aria-label="Categories">
        <h2 class="m-0 mb-4 text-xl font-semibold">Browse by category</h2>
        <ul class="m-0 grid list-none gap-4 p-0 sm:grid-cols-2 lg:grid-cols-3">
          {{#each CATEGORIES as |category|}}
            <li>
              <Item
                @as="a"
                @variant="outline"
                href="#"
                class="h-full"
                {{on "click" (fn @onCategory category)}}
                as |i|
              >
                <i.Media @variant="icon"><Icon @icon={{category.icon}} /></i.Media>
                <i.Content>
                  <i.Title @as="h3">{{category.name}}</i.Title>
                  <i.Description>{{category.description}}</i.Description>
                </i.Content>
              </Item>
            </li>
          {{/each}}
        </ul>
      </nav>

      <section aria-labelledby="help-popular-title">
        <h2 id="help-popular-title" class="m-0 mb-4 text-xl font-semibold">Popular articles</h2>
        <ArticleList @articles={{POPULAR}} data-help-popular />
      </section>
    {{/if}}

    <section aria-labelledby="help-questions-title">
      <h2 id="help-questions-title" class="m-0 mb-2 text-xl font-semibold">
        Frequently asked questions
      </h2>
      <Accordion @type="single" @collapsible={{true}} as |accordion|>
        {{#each QUESTIONS as |question|}}
          <accordion.Item @value={{question.id}} as |item|>
            <item.Trigger class="max-md:min-h-11">{{question.question}}</item.Trigger>
            <item.Content>{{question.answer}}</item.Content>
          </accordion.Item>
        {{/each}}
      </Accordion>
    </section>
  </div>
</template>

export default HelpHome
