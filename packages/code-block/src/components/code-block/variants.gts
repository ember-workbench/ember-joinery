import Component from '@glimmer/component'
import ToggleGroup from '@ember-joinery/ember/components/toggle-group'
import { translate } from '@ember-joinery/primitives/i18n'
import type { CodeVariant } from '../../code-variant.ts'
import { codeVariantChoice } from '../../-private/code-variant-choice.ts'
import { highlightedCode } from '../../highlighted-code.ts'
import { messages } from '../../messages.ts'
import CodeBlockContent from './content.gts'
import CodeBlockCopyButton from './copy-button.gts'
import CodeBlockLine from './line.gts'

export interface CodeBlockVariantsSignature {
  Args: {
    variants: CodeVariant[]
    label?: string
  }
}

/**
 * The view of `<CodeBlock @variants>`: a header with a toggle and a copy button, the note of the
 * chosen variant, and its code. The choice is the page's, so all blocks switch together.
 */
export default class CodeBlockVariants extends Component<CodeBlockVariantsSignature> {
  choice = codeVariantChoice()

  get selected(): CodeVariant {
    const name = this.choice.value
    return this.args.variants.find(variant => variant.name === name) ?? this.args.variants[0]!
  }

  /** The chosen variant alone, so its content (and its highlighter) is new on each switch. */
  get shown(): CodeVariant[] {
    return [this.selected]
  }

  get label(): string {
    return this.args.label ?? translate(this, messages.variants)
  }

  /** A click on the pressed item gives `''`: the block keeps its variant. */
  select = (name: string): void => {
    if (name) this.choice.value = name
  }

  <template>
    <div class="jn-code-block-header" data-slot="code-block-header" data-test-jn-part="header">
      <ToggleGroup
        @type="single"
        @variant="outline"
        @size="sm"
        @spacing={{0}}
        @value={{this.selected.name}}
        @onValueChange={{this.select}}
        @name="variants"
        class="jn-code-block-variants"
        aria-label={{this.label}}
        as |g|
      >
        {{#each @variants key="name" as |variant|}}
          <g.Item @value={{variant.name}}>{{variant.label}}</g.Item>
        {{/each}}
      </ToggleGroup>
      <div class="jn-code-block-actions" data-slot="code-block-actions" data-test-jn-part="actions">
        <CodeBlockCopyButton @value={{this.selected.code}} />
      </div>
    </div>
    {{#each this.shown key="name" as |variant|}}
      {{#if variant.note}}
        <p
          class="jn-code-block-note"
          data-slot="code-block-note"
          data-test-jn-part="variant-note"
        >{{variant.note}}</p>
      {{/if}}
      {{#if variant.lang}}
        <CodeBlockContent>
          {{#each (highlightedCode variant.code variant.lang) as |line|}}
            <CodeBlockLine @code={{line}} />
          {{/each}}
        </CodeBlockContent>
      {{else}}
        <CodeBlockContent @code={{variant.code}} />
      {{/if}}
    {{/each}}
  </template>
}
