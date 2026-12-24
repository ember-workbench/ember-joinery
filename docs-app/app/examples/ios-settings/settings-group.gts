import type { TOC } from '@ember/component/template-only'

export interface SettingsGroupSignature {
  Args: {
    /** The name of the group. With `@header={{false}}`, only assistive technology gets it. */
    title: string
    /** Whether the name shows above the group. Default `true`. */
    header?: boolean
    /** A note below the group. */
    note?: string
  }
  Blocks: {
    /** The rows: `SettingsRow` components. */
    default: []
  }
}

const hidden = (header: boolean | undefined): boolean => header === false

/**
 * An inset group of rows: a rounded box with a line between its rows, a header above it and a
 * note below it.
 */
const SettingsGroup: TOC<SettingsGroupSignature> = <template>
  <section aria-label={{@title}} class="flex flex-col gap-1.5">
    {{#unless (hidden @header)}}
      <h2 class="m-0 px-4 text-xs font-medium tracking-wide text-muted-foreground uppercase">
        {{@title}}
      </h2>
    {{/unless}}
    <div class="overflow-hidden rounded-xl border border-border bg-card text-card-foreground">
      {{yield}}
    </div>
    {{#if @note}}
      <p class="m-0 px-4 text-xs text-muted-foreground">{{@note}}</p>
    {{/if}}
  </section>
</template>

export default SettingsGroup
