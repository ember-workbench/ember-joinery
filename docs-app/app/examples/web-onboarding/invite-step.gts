import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Plus, X } from 'lucide'
import { Button, Field, FieldGroup, FieldLabel, Icon, Input } from '@ember-joinery/ember'

const number = (index: number) => index + 1
const many = (invites: string[]) => invites.length > 1

/** The repeatable email field: one row for each teammate, and a button that adds a row. */
const InviteStep: TOC<{
  Args: {
    invites: string[]
    onChange: (index: number, email: string) => void
    onAdd: () => void
    onRemove: (index: number) => void
  }
}> = <template>
  <FieldGroup>
    {{! Keyed by position, so an input keeps focus while the user types in it. }}
    {{#each @invites key="@index" as |email index|}}
      <Field>
        <FieldLabel for="onboarding-invite-{{index}}">Teammate {{number index}}</FieldLabel>
        <div class="flex gap-2">
          <Input
            id="onboarding-invite-{{index}}"
            type="email"
            placeholder="name@example.com"
            class="max-md:h-11"
            @value={{email}}
            @onValueChange={{fn @onChange index}}
          />
          {{#if (many @invites)}}
            <Button
              @variant="ghost"
              @size="icon"
              type="button"
              class="max-md:size-11"
              aria-label="Remove teammate {{number index}}"
              {{on "click" (fn @onRemove index)}}
            >
              <Icon @icon={{X}} />
            </Button>
          {{/if}}
        </div>
      </Field>
    {{/each}}
    <Button
      @name="add-invite"
      @variant="outline"
      type="button"
      class="self-start max-md:h-11"
      {{on "click" @onAdd}}
    >
      <Icon @icon={{Plus}} />
      Add another
    </Button>
  </FieldGroup>
</template>

export default InviteStep
