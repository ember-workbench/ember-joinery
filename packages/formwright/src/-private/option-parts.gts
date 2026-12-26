/*
 * The parts that the block of a radio group or a checkbox group control gets for each option:
 * `<field.Control as |option plan|><option.Title>…</option.Title></field.Control>`. The block
 * writes the content of the option, and the control keeps its radio or checkbox, its ids and
 * its names.
 */
import type { TOC } from '@ember/component/template-only'
import type { ComponentLike } from '@glint/template'
import { FieldContent, FieldDescription, FieldLabel, FieldTitle } from '@ember-joinery/ember'

/** `option.Title` of a card: the card's title, which names its radio (`aria-labelledby`). */
export const CardTitle: TOC<{
  Args: { id: string }
  Element: HTMLElement
  Blocks: { default: [] }
}> = <template>
  <FieldTitle id={{@id}} ...attributes>{{yield}}</FieldTitle>
</template>

/** `option.Title` of a list: the label of its radio or checkbox (`<label for>`). */
export const ChoiceLabel: TOC<{
  Args: { control: string }
  Element: HTMLLabelElement
  Blocks: { default: [] }
}> = <template>
  <FieldLabel for={{@control}} ...attributes>{{yield}}</FieldLabel>
</template>

/** What the block of a radio group or a checkbox group control gets for each option. */
export interface ChoiceOptionParts {
  /** The option's label: a card's title, or the label of its radio or checkbox. */
  Title: ComponentLike<{ Element: HTMLElement; Blocks: { default: [] } }>
  /** The option's description, under its label. */
  Description: typeof FieldDescription
}

interface ChoiceTextSignature {
  Args: {
    /** The id of the radio or checkbox that the label names. */
    control: string
    label: string
    description: string | undefined
  }
}

/** A choice with no block: its label, or its label and description in a `FieldContent`. */
export const ChoiceText: TOC<ChoiceTextSignature> = <template>
  {{#if @description}}
    <FieldContent>
      <FieldLabel for={{@control}}>{{@label}}</FieldLabel>
      <FieldDescription>{{@description}}</FieldDescription>
    </FieldContent>
  {{else}}
    <FieldLabel for={{@control}} class="jn-formwright-option-label">{{@label}}</FieldLabel>
  {{/if}}
</template>
