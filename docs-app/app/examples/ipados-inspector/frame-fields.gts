import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { Field, FieldGroup, FieldLabel, Input, Textarea, ToggleGroup } from '@ember-joinery/ember'
import { SHOTS, type Frame, type FrameField } from './data.ts'

export interface FrameFieldsSignature {
  Args: {
    frame: Frame
    /** Changes a field of the frame. */
    onChange: (field: FrameField, value: string) => void
  }
}

/**
 * The inspector's content: the fields of the selected frame. Each change goes to the document
 * at once. The text has the main colour, because muted text on glass can be too light.
 */
const FrameFields: TOC<FrameFieldsSignature> = <template>
  <FieldGroup>
    <Field>
      <FieldLabel for="frame-title">Title</FieldLabel>
      <Input
        id="frame-title"
        class="h-11"
        @value={{@frame.title}}
        @onValueChange={{fn @onChange "title"}}
      />
    </Field>
    <Field>
      <span id="frame-shot" class="text-sm font-medium">Shot</span>
      <ToggleGroup
        @type="single"
        @variant="outline"
        @spacing={{0}}
        @value={{@frame.shot}}
        @onValueChange={{fn @onChange "shot"}}
        aria-labelledby="frame-shot"
        class="w-full"
        as |group|
      >
        {{#each SHOTS as |shot|}}
          <group.Item @value={{shot}} class="h-11 flex-1">{{shot}}</group.Item>
        {{/each}}
      </ToggleGroup>
    </Field>
    <Field>
      <FieldLabel for="frame-notes">Notes</FieldLabel>
      <Textarea
        id="frame-notes"
        rows="4"
        @value={{@frame.notes}}
        @onValueChange={{fn @onChange "notes"}}
      />
    </Field>
  </FieldGroup>
  <dl class="m-0 mt-6 grid grid-cols-2 gap-2 text-sm">
    <dt>Duration</dt>
    <dd class="m-0 text-end tabular-nums">{{@frame.seconds}} s</dd>
  </dl>
</template>

export default FrameFields
