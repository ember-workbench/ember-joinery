import type { TOC } from '@ember/component/template-only'
import { htmlSafe } from '@ember/template'
import { SECTIONS } from './data.ts'

/** The size of the page for a zoom in percent. The number comes from the shell, not the user. */
const scale = (zoom: number) => htmlSafe(`zoom: ${zoom / 100}`)

interface CanvasSignature {
  Args: {
    /** The zoom in percent. */
    zoom: number
  }
}

/** The canvas: the document as one page, in the middle of the window. */
const Canvas: TOC<CanvasSignature> = <template>
  <main class="p-4 md:p-8">
    <div
      class="mx-auto max-w-2xl rounded-sm border bg-card px-6 py-8 text-card-foreground shadow-sm md:px-12 md:py-10 border-border"
      style={{scale @zoom}}
    >
      {{#each SECTIONS as |section|}}
        <h2 class="m-0 pt-4 pb-2 text-lg font-semibold first:pt-0">{{section.heading}}</h2>
        {{#each section.paragraphs as |paragraph|}}
          <p class="m-0 pb-3 text-sm leading-6">{{paragraph}}</p>
        {{/each}}
      {{/each}}
    </div>
  </main>
</template>

export default Canvas
