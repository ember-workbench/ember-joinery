import Component from '@glimmer/component'
import type { TOC } from '@ember/component/template-only'
import { hash } from '@ember/helper'
import type { ControlSignature, OptionArgs } from '@ember-formwright/ember'
import {
  Field,
  FieldContent,
  FieldDescription,
  FieldLabel,
  FieldTitle,
  RadioGroup,
} from '@ember-joinery/ember'
import {
  descriptionOf,
  isEmpty,
  isOptionDisabled,
  keyString,
  labelOf,
  matches,
  toStored,
  type OptionAccessor,
} from '../-private/options.ts'
import { trueWhen } from '../-private/attributes.ts'
import {
  CardTitle,
  ChoiceLabel,
  ChoiceText,
  type ChoiceOptionParts,
} from '../-private/option-parts.gts'

/** How a radio group shows its choices. */
export type RadioGroupControlVariant = 'list' | 'card'

export interface RadioGroupControlSignature {
  Args: ControlSignature<unknown, OptionArgs>['Args'] & {
    /**
     * `list` (the default): each choice a radio and its label. `card`: each choice a card
     * (a `FieldLabel` around a horizontal `Field`) with its title and description, and the radio
     * at its end, which highlights while it is chosen.
     */
    variant?: RadioGroupControlVariant
    /**
     * Each option's description, shown under its label: a property name or a function. Default:
     * the option's `description`, if it has one.
     */
    optionDescription?: OptionAccessor
  }
  Blocks: {
    /**
     * The content of each choice, in place of its label and description: `option.Title` (a
     * card's title, or the radio's label) and `option.Description`, given the option. The
     * control keeps the radio, its id and its name.
     */
    default: [option: ChoiceOptionParts, data: unknown]
  }
  /** The RadioGroup's root, a `<div role="radiogroup">`. */
  Element: HTMLDivElement
}

interface RadioCardSignature {
  Args: { id: string; invalid: boolean | undefined }
  Blocks: { content: []; radio: [] }
}

/**
 * A choice of `@variant="card"`: the content, then the radio at its end. The radio names itself
 * by the card's title (aria-labelledby): axe can't read a name through the field's role="group"
 * inside the label, though browsers do.
 */
const RadioCard: TOC<RadioCardSignature> = <template>
  <FieldLabel for={{@id}}>
    <Field @orientation="horizontal" @invalid={{@invalid}}>
      <FieldContent>
        {{yield to="content"}}
      </FieldContent>
      {{yield to="radio"}}
    </Field>
  </FieldLabel>
</template>

interface CardTextSignature {
  Args: { titleId: string; title: string; description: string | undefined }
}

/** The content of a card with no block: its title, and its description if it has one. */
const CardText: TOC<CardTextSignature> = <template>
  <FieldTitle id={{@titleId}}>{{@title}}</FieldTitle>
  {{#if @description}}
    <FieldDescription>{{@description}}</FieldDescription>
  {{/if}}
</template>

/**
 * Joinery's Radio Group as a Formwright control, `@control="radio"`: one radio for each of the
 * field's `@options`, storing the option chosen (or its key, with `@storeKey`). The arrow keys
 * move between the radios, and the group is one tab stop. Its field is a `FieldSet` under a
 * legend. `@variant="card"` shows each choice as a card with its description.
 *
 * With a block, the block writes each choice, given its parts and its option:
 *
 *   <f.Field @for="plan" @control="radio" @options={{plans}} as |field|>
 *     <field.Control @variant="card" as |option plan|>
 *       <option.Title>{{plan.name}}</option.Title>
 *       <option.Description>{{plan.price}}</option.Description>
 *     </field.Control>
 *   </f.Field>
 */
export class RadioGroupControl extends Component<RadioGroupControlSignature> {
  get options(): readonly unknown[] {
    return this.args.options ?? []
  }

  get value(): string | null {
    if (isEmpty(this.args.value)) return null
    const selected = this.options.find(option =>
      matches(this.args.value, option, this.args.optionKey),
    )
    return selected === undefined ? null : this.keyFor(selected)
  }

  get isCard(): boolean {
    return this.args.variant === 'card'
  }

  get disabled(): boolean {
    return Boolean(this.args.disabled || this.args.readonly)
  }

  /** The first radio takes the field's id, so focusing the field lands on the group. */
  idFor = (index: number): string => (index === 0 ? this.args.id : `${this.args.id}-${index}`)
  titleIdFor = (index: number): string => `${this.idFor(index)}-title`
  keyFor = (option: unknown): string => keyString(option, this.args.optionKey)
  labelFor = (option: unknown): string => labelOf(option, this.args.optionLabel)
  descriptionFor = (option: unknown): string | undefined =>
    descriptionOf(option, this.args.optionDescription)
  isDisabled = (option: unknown): boolean => isOptionDisabled(option)

  choose = (key: string): void => {
    const option = this.options.find(o => this.keyFor(o) === key)
    if (option !== undefined) {
      this.args.onChange(toStored(option, this.args.storeKey, this.args.optionKey))
    }
  }

  <template>
    <RadioGroup
      @value={{this.value}}
      @onValueChange={{this.choose}}
      @disabled={{this.disabled}}
      @required={{@required}}
      @formName={{@name}}
      aria-invalid={{trueWhen @invalid}}
      data-test-fw-control={{@type}}
      ...attributes
      as |group|
    >
      {{#each this.options as |option index|}}
        {{#if this.isCard}}
          <RadioCard @id={{this.idFor index}} @invalid={{@invalid}}>
            <:content>
              {{#if (has-block)}}
                {{yield
                  (hash
                    Title=(component CardTitle id=(this.titleIdFor index))
                    Description=FieldDescription
                  )
                  option
                }}
              {{else}}
                <CardText
                  @titleId={{this.titleIdFor index}}
                  @title={{this.labelFor option}}
                  @description={{this.descriptionFor option}}
                />
              {{/if}}
            </:content>
            <:radio>
              <group.Item
                @value={{this.keyFor option}}
                @disabled={{this.isDisabled option}}
                {{! eslint-disable-next-line ember/template-no-duplicate-id -- Only one branch of the if renders. }}
                id={{this.idFor index}}
                aria-labelledby={{this.titleIdFor index}}
                aria-invalid={{trueWhen @invalid}}
                data-test-fw-option={{this.keyFor option}}
              />
            </:radio>
          </RadioCard>
        {{else}}
          <Field @orientation="horizontal" @invalid={{@invalid}}>
            <group.Item
              @value={{this.keyFor option}}
              @disabled={{this.isDisabled option}}
              id={{this.idFor index}}
              aria-invalid={{trueWhen @invalid}}
              data-test-fw-option={{this.keyFor option}}
            />
            {{#if (has-block)}}
              <FieldContent class="jn-formwright-option-content">
                {{yield
                  (hash
                    Title=(component ChoiceLabel control=(this.idFor index))
                    Description=FieldDescription
                  )
                  option
                }}
              </FieldContent>
            {{else}}
              <ChoiceText
                @control={{this.idFor index}}
                @label={{this.labelFor option}}
                @description={{this.descriptionFor option}}
              />
            {{/if}}
          </Field>
        {{/if}}
      {{/each}}
    </RadioGroup>
  </template>
}
