import type { TOC } from '@ember/component/template-only'
import { RadioGroup } from '@ember-joinery/ember'
import SettingsGroup from './settings-group.gts'
import SettingsRow from './settings-row.gts'
import type { Choice } from './data.ts'

export interface ChoiceScreenSignature {
  Args: {
    choice: Choice
    value: string
    onChange: (value: string) => void
  }
}

/** The screen that a row pushes: the values of one setting, as a radio group in a group. */
const ChoiceScreen: TOC<ChoiceScreenSignature> = <template>
  <SettingsGroup @title={{@choice.title}} @header={{false}} @note={{@choice.note}}>
    <RadioGroup
      aria-label={{@choice.title}}
      class="gap-0"
      @value={{@value}}
      @onValueChange={{@onChange}}
      as |group|
    >
      {{#each @choice.options as |name|}}
        <SettingsRow @title={{name}}>
          <group.Item @value={{name}} />
        </SettingsRow>
      {{/each}}
    </RadioGroup>
  </SettingsGroup>
</template>

export default ChoiceScreen
