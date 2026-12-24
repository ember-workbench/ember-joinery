import type { TOC } from '@ember/component/template-only'
import { Field, FieldContent, FieldLabel, FieldTitle, RadioGroup } from '@ember-joinery/ember'
import { PLANS, type PlanId } from './data.ts'

/**
 * The plans, as cards in a radio group. Each radio has its card's title as its name
 * (`aria-labelledby`), because axe does not read a name through the field inside the label.
 */
const PlanStep: TOC<{
  Args: { plan: PlanId; onPlan: (plan: string) => void }
}> = <template>
  <RadioGroup @value={{@plan}} @onValueChange={{@onPlan}} aria-label="Plan" as |group|>
    {{#each PLANS as |plan|}}
      <FieldLabel for="onboarding-plan-{{plan.id}}">
        <Field @orientation="horizontal">
          <FieldContent>
            <FieldTitle id="onboarding-plan-{{plan.id}}-title">
              {{plan.name}}
              <span class="font-normal">· {{plan.price}}</span>
            </FieldTitle>
            {{! Not a FieldDescription: its muted colour has too little contrast on the card that is picked. }}
            <p class="m-0 text-sm font-normal">{{plan.description}}</p>
          </FieldContent>
          <group.Item
            @value={{plan.id}}
            id="onboarding-plan-{{plan.id}}"
            aria-labelledby="onboarding-plan-{{plan.id}}-title"
          />
        </Field>
      </FieldLabel>
    {{/each}}
  </RadioGroup>
</template>

export default PlanStep
