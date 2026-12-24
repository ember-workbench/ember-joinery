import type { TOC } from '@ember/component/template-only'
import { Label, Select } from '@ember-joinery/ember'
import type { Option } from './data.ts'

interface GroupSignature {
  Args: {
    /** The caption of the group. */
    label: string
  }
  Blocks: { default: [] }
}

/** A group of rows: a caption, and a box with a line between two rows. */
export const Group: TOC<GroupSignature> = <template>
  <fieldset class="m-0 min-w-0 border-0 p-0">
    <legend class="px-1 pb-2 text-sm font-medium">{{@label}}</legend>
    <div
      class="divide-y rounded-lg border bg-card text-card-foreground border-border divide-border"
    >{{yield}}</div>
  </fieldset>
</template>

interface RowSignature {
  Args: {
    label: string
    /** The id of the control in the row, which the label names. */
    for: string
  }
  Blocks: { default: [] }
}

/** One row: the label at the start, the control at the end. It is 44px high or more. */
export const Row: TOC<RowSignature> = <template>
  <div class="flex min-h-12 items-center justify-between gap-4 px-4 py-2">
    <Label for={{@for}}>{{@label}}</Label>
    {{yield}}
  </div>
</template>

interface ChoiceSignature {
  Args: {
    /** The id of the trigger, the same as the row's `@for`. */
    id: string
    options: Option[]
    /** The value at the start. An app gives `@value` and `@onValueChange` from its settings. */
    value: string
  }
}

/** A Select for a row. */
export const Choice: TOC<ChoiceSignature> = <template>
  <Select @defaultValue={{@value}} as |s|>
    <s.Trigger id={{@id}} @size="sm" class="w-44 max-md:h-11">
      <s.Value />
    </s.Trigger>
    <s.Content>
      {{#each @options as |option|}}
        <s.Item @value={{option.value}}>{{option.label}}</s.Item>
      {{/each}}
    </s.Content>
  </Select>
</template>
