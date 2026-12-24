import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { Label, Select, Switch } from '@ember-joinery/ember'
import type { SettingsPane, SettingsRow } from './data.ts'

/** The values that the user changed, by the id of the row. */
export type SettingsValues = Record<string, boolean | string>

const is = (a: string, b: string) => a === b

const idOf = (row: SettingsRow) => `macos-settings-sidebar-${row.id}`

/** The value of a row now: the user's, or the one from the start. */
const valueOf = (values: SettingsValues, row: SettingsRow) => values[row.id] ?? row.value

const checked = (values: SettingsValues, row: SettingsRow) => valueOf(values, row) === true

const text = (values: SettingsValues, row: SettingsRow) => String(valueOf(values, row))

interface SettingsFormSignature {
  Args: {
    pane: SettingsPane
    values: SettingsValues
    /** Called with the id of a row and its new value. */
    onChange: (id: string, value: boolean | string) => void
  }
}

/**
 * The form of a pane: groups of rows. A row has its label at the start and its control at the
 * end, and a line is between two rows.
 */
const SettingsForm: TOC<SettingsFormSignature> = <template>
  <div class="mx-auto flex max-w-2xl flex-col gap-6 p-4 md:p-6">
    {{#each @pane.groups as |group|}}
      <fieldset class="m-0 min-w-0 border-0 p-0">
        <legend class="px-1 pb-2 text-sm font-medium">{{group.label}}</legend>
        <div
          class="divide-y rounded-lg border bg-card text-card-foreground border-border divide-border"
        >
          {{#each group.rows key="id" as |row|}}
            <div class="flex min-h-12 items-center justify-between gap-4 px-4 py-2">
              {{#if (is row.kind "switch")}}
                <Label data-row-label for={{idOf row}}>{{row.label}}</Label>
                <Switch
                  id={{idOf row}}
                  @checked={{checked @values row}}
                  @onCheckedChange={{fn @onChange row.id}}
                />
              {{else if (is row.kind "select")}}
                <Label data-row-label for={{idOf row}}>{{row.label}}</Label>
                <Select @value={{text @values row}} @onValueChange={{fn @onChange row.id}} as |s|>
                  <s.Trigger id={{idOf row}} @size="sm" class="w-48 max-md:h-11">
                    <s.Value />
                  </s.Trigger>
                  <s.Content>
                    {{#each row.options as |option|}}
                      <s.Item @value={{option}}>{{option}}</s.Item>
                    {{/each}}
                  </s.Content>
                </Select>
              {{else}}
                <span data-row-label class="text-sm font-medium">{{row.label}}</span>
                <span class="text-sm">{{text @values row}}</span>
              {{/if}}
            </div>
          {{/each}}
        </div>
      </fieldset>
    {{/each}}
  </div>
</template>

export default SettingsForm
