/*
 * The items of a `<Questionnaire>` without `@items`: the questionnaire reads their definitions
 * from the template.
 *
 * Before its own block, the questionnaire renders the same block in an element outside the
 * page, with parts that only declare. Each `q.Item` there adds itself to the questionnaire's
 * `PartRegistry` in its constructor, and each `i.Choice` adds itself to its item's registry.
 * They render markers, so the questionnaire knows their template order (an item that an
 * `{{#if}}` adds later is constructed last, but its marker is in its place). The other parts
 * render nothing, and the values that the block reads (`q.current`, `i.isActive`) are
 * constants. The questionnaire then reads the definitions, so the progress, the actions and
 * the shortcuts are right in the first render, as with `@items` (see PartRegistry in
 * @ember-joinery/primitives).
 */
import Component from '@glimmer/component'
import type { TOC } from '@ember/component/template-only'
import { hash } from '@ember/helper'
import type Owner from '@ember/owner'
import { part } from '@ember-joinery/primitives/part'
import { PartRegistry } from '@ember-joinery/primitives/part-registry'
import type {
  QuestionnaireChoiceDefinition,
  QuestionnaireItemDefinition,
} from '@ember-joinery/primitives/questionnaire'

let keys = 0

/** A part that renders nothing, and not its block. */
export const Inert: TOC<{ Args: object; Blocks: { default: unknown[] } }> = <template></template>

/** A part that renders only its block: `i.Choices`, which holds the choices. */
export const Transparent: TOC<{ Args: object; Blocks: { default: [] } }> = <template>
  {{yield}}
</template>

/** A modifier that does nothing: `{{q.next}}` and `{{i.title}}` while the block declares. */
export const inertModifier = part<HTMLElement, object>(() => ({}))

interface ChoiceSignature {
  Args: {
    value: string
    disabled?: boolean
    /** @internal Its item. */
    item: ItemDeclaration
  }
}

/** `i.Choice` while the block declares: one fixed answer of its item. */
export class ChoiceDeclaration extends Component<ChoiceSignature> {
  readonly key = `jn-choice-${++keys}`

  constructor(owner: Owner, args: ChoiceSignature['Args']) {
    super(owner, args)
    args.item.choices.add(this)
  }

  get definition(): QuestionnaireChoiceDefinition {
    return this.args.disabled
      ? { value: this.args.value, disabled: true }
      : { value: this.args.value }
  }

  override willDestroy(): void {
    super.willDestroy()
    this.args.item.choices.remove(this)
  }

  <template>
    <i data-jn-choice={{this.key}}></i>
  </template>
}

interface ItemSignature {
  Args: {
    name: string
    required?: boolean
    disabled?: boolean
    /** @internal The questionnaire's registry. */
    registry: PartRegistry<ItemDeclaration>
  }
  Blocks: { default: [unknown] }
}

/** `q.Item` while the block declares: one item, with its choices. */
export class ItemDeclaration extends Component<ItemSignature> {
  readonly key = `jn-item-${++keys}`
  readonly choices = new PartRegistry<ChoiceDeclaration>()

  constructor(owner: Owner, args: ItemSignature['Args']) {
    super(owner, args)
    args.registry.add(this)
  }

  /** Its definition, with its choices in the order of their markers in `element`. */
  definitionIn(element: Element): QuestionnaireItemDefinition {
    const { name, required, disabled } = this.args
    const markers = [...element.querySelectorAll('[data-jn-choice]')].map(marker =>
      marker.getAttribute('data-jn-choice'),
    )
    const choices = [...this.choices.items]
      .sort((a, b) => markers.indexOf(a.key) - markers.indexOf(b.key))
      .map(choice => choice.definition)
    return {
      name,
      ...(required && { required: true }),
      ...(disabled && { disabled: true }),
      choices,
    }
  }

  override willDestroy(): void {
    super.willDestroy()
    this.args.registry.remove(this)
  }

  <template>
    <div data-jn-item={{this.key}}>
      {{yield
        (hash
          Title=Inert
          Description=Inert
          Choices=Transparent
          Choice=(component ChoiceDeclaration item=this)
          ChoiceDescription=Inert
          Input=Inert
          Error=Inert
          title=inertModifier
          description=inertModifier
          name=@name
          status="unanswered"
          isActive=false
          isInvalid=false
        )
      }}
    </div>
  </template>
}

/** The definitions of the declared items, in the order of their markers in `element`. */
export function declaredItems(
  element: Element,
  items: readonly ItemDeclaration[],
): QuestionnaireItemDefinition[] {
  const markers = [...element.querySelectorAll('[data-jn-item]')]
  const byKey = new Map(items.map(item => [item.key, item]))
  return markers.flatMap(marker => {
    const item = byKey.get(marker.getAttribute('data-jn-item') ?? '')
    return item ? [item.definitionIn(marker)] : []
  })
}
