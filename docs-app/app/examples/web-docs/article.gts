import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { ArrowLeft, ArrowRight } from 'lucide'
import { Badge, Icon } from '@ember-joinery/ember'
import type { DocPage } from './data.ts'

/** The article: its title, its sections, and the links to the pages before and after it. */
const Article: TOC<{
  Args: {
    page: DocPage
    version: string
    previous?: DocPage
    next?: DocPage
    onPick: (id: string, event: Event) => void
  }
  Element: HTMLElement
}> = <template>
  <article class="mx-auto w-full max-w-3xl px-4 py-8 md:px-8 box-border" ...attributes>
    <header class="flex flex-col gap-2 border-b pb-6 border-border">
      <p class="m-0 flex items-center gap-2 text-sm text-muted-foreground">
        {{@page.group}}
        <Badge @variant="outline">{{@version}}</Badge>
      </p>
      <h1 class="m-0 text-3xl font-semibold tracking-tight">{{@page.title}}</h1>
      <p class="m-0 text-lg text-muted-foreground">{{@page.lead}}</p>
    </header>
    {{#each @page.sections as |section|}}
      {{! The margin keeps a heading clear of the sticky header when a link scrolls to it. }}
      <h2
        id={{section.id}}
        class="mt-10 mb-3 scroll-mt-[calc(var(--jn-app-shell-top)+1.5rem)] text-xl font-semibold tracking-tight"
      >{{section.heading}}</h2>
      {{#each section.body as |paragraph|}}
        <p class="my-3 leading-7">{{paragraph}}</p>
      {{/each}}
    {{/each}}
    <nav aria-label="Pages" class="mt-12 grid gap-3 border-t pt-6 sm:grid-cols-2 border-border">
      {{#if @previous}}
        <a
          href="#"
          class="flex min-h-11 flex-col gap-1 rounded-lg border p-4 text-foreground no-underline hover:bg-accent border-border"
          {{on "click" (fn @onPick @previous.id)}}
        >
          <span class="flex items-center gap-1 text-sm text-muted-foreground">
            <Icon @icon={{ArrowLeft}} class="jn-rtl-flip size-4" />
            Previous
          </span>
          <span class="font-medium">{{@previous.title}}</span>
        </a>
      {{/if}}
      {{#if @next}}
        <a
          href="#"
          class="flex min-h-11 flex-col items-end gap-1 rounded-lg border p-4 text-foreground no-underline hover:bg-accent sm:col-start-2 border-border"
          {{on "click" (fn @onPick @next.id)}}
        >
          <span class="flex items-center gap-1 text-sm text-muted-foreground">
            Next
            <Icon @icon={{ArrowRight}} class="jn-rtl-flip size-4" />
          </span>
          <span class="font-medium">{{@next.title}}</span>
        </a>
      {{/if}}
    </nav>
  </article>
</template>

export default Article
