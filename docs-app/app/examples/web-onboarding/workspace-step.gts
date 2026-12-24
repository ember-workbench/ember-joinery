import type { TOC } from '@ember/component/template-only'
import { Field, FieldDescription, FieldGroup, FieldLabel, Input } from '@ember-joinery/ember'

/** `Fernbank Labs` to `fernbank-labs`: the address of the workspace. */
const slug = (name: string) =>
  name
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-|-$/g, '') || 'your-team'

const WorkspaceStep: TOC<{
  Args: { name: string; onName: (name: string) => void }
}> = <template>
  <FieldGroup>
    <Field>
      <FieldLabel for="onboarding-workspace">Workspace name</FieldLabel>
      <Input
        id="onboarding-workspace"
        placeholder="Fernbank Labs"
        autocomplete="organization"
        class="max-md:h-11"
        @value={{@name}}
        @onValueChange={{@onName}}
      />
      <FieldDescription>fernbank.test/{{slug @name}}</FieldDescription>
    </Field>
  </FieldGroup>
</template>

export default WorkspaceStep
