import type { TOC } from '@ember/component/template-only'
import { Card } from '@ember-joinery/ember'

interface AnnotatedSectionSignature {
  Args: {
    /** The name of the group of fields. */
    title: string
    /** One line that says what the fields are for. */
    description: string
  }
  Blocks: { default: [] }
  Element: HTMLElement
}

/**
 * A group of settings: the title and the description on one side, the fields in a card on the
 * other. Below the `lg` breakpoint, the card goes below the text.
 */
const AnnotatedSection: TOC<AnnotatedSectionSignature> = <template>
  <section
    class="grid gap-4 border-b py-6 first:pt-0 last:border-b-0 lg:grid-cols-[13rem_minmax(0,1fr)] lg:gap-8 border-border"
    ...attributes
  >
    <div>
      <h2 class="m-0 text-sm font-medium">{{@title}}</h2>
      <p class="mt-1 mb-0 text-sm text-muted-foreground">{{@description}}</p>
    </div>
    <Card as |c|>
      <c.Content>{{yield}}</c.Content>
    </Card>
  </section>
</template>

export default AnnotatedSection
