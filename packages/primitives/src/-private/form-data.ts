/*
 * Reads a form's data out of one of its events, as an object. Ported from form-data-utils
 * 0.6.0's `dataFrom` (MIT, NullVoxPopuli; https://github.com/NullVoxPopuli/form-data-utils),
 * which ember-primitives' Form uses, with one change: a `<button>` counts only as the submitter
 * of a submit event. Joinery's Checkbox, Switch and radio items are buttons that repeat their
 * `name` on a hidden native input (see form-control.ts), and the original treats a named button
 * as that field's value, or fails when a name is shared by a button and an input.
 */

/** One field's value, as `dataFromEvent` reads it. */
export type NativeFormValue =
  | string
  | number
  | boolean
  | Date
  | File
  | null
  | undefined
  | Array<string | boolean | File | null | undefined>

/** A form's data, by field name. */
export type NativeFormData = Record<string, NativeFormValue | FormDataEntryValue>

function getRadioCheckboxValue(element: HTMLInputElement): string | boolean | null | undefined {
  if (element.disabled) return undefined
  if (element.getAttribute('value') === null) return element.checked
  return element.checked ? element.value : null
}

function getSelectValue(field: HTMLSelectElement): string | null | Array<string> {
  if (field.multiple) {
    if (field.selectedIndex === -1) return []
    return [...field.options]
      .filter(option => !option.disabled && option.selected && option.value !== '')
      .map(option => option.value)
  }
  if (field.selectedIndex === -1) return null
  let value: string | null = null
  for (const option of field.options) {
    if (!option.disabled && option.selected) value = option.value === '' ? null : option.value
  }
  return value
}

/** The value of a number, or null for a field that holds none. */
function numberOrNull(field: HTMLInputElement): number | null {
  return Number.isNaN(field.valueAsNumber) ? null : field.valueAsNumber
}

function getFileValue(field: HTMLInputElement): File | null | File[] {
  if (field.multiple) return [...(field.files ?? [])]
  return field.files?.[0] ?? null
}

/** The value of the radio that is checked, of those with the field's name. */
function getRadioValue(field: HTMLInputElement, related: HTMLInputElement[]): NativeFormValue {
  const radio = related.length > 1 ? related.find(item => item.checked) : field
  return radio ? getRadioCheckboxValue(radio) : null
}

/** The value of a checkbox, or a list of the checked ones where several have its name. */
function getCheckboxValue(field: HTMLInputElement, related: HTMLInputElement[]): NativeFormValue {
  return related.length > 1
    ? related.filter(box => box.checked).map(getRadioCheckboxValue)
    : getRadioCheckboxValue(field)
}

/** The value of an `<input>`. A type that is not converted keeps `text`, what `FormData` has. */
function getInputValue(
  field: HTMLInputElement,
  related: HTMLInputElement[],
  text: NativeFormData[string],
): NativeFormData[string] {
  switch (field.type) {
    case 'number':
    case 'range':
      return numberOrNull(field)
    case 'date':
      return field.valueAsDate
    case 'datetime-local': {
      const time = numberOrNull(field)
      return time === null ? null : new Date(time)
    }
    case 'checkbox':
      return getCheckboxValue(field, related)
    case 'radio':
      return getRadioValue(field, related)
    case 'file':
      return getFileValue(field)
    default:
      return text
  }
}

/** What a field gives: a select and an input by their type, and each other one its text. */
function convert(
  form: HTMLFormElement,
  field: Element,
  name: string,
  text: NativeFormData[string],
): NativeFormData[string] {
  if (field instanceof HTMLSelectElement) return getSelectValue(field)
  if (!(field instanceof HTMLInputElement)) return text
  const related = [...form.elements].filter(
    (element): element is HTMLInputElement =>
      element instanceof HTMLInputElement && element.name === name,
  )
  return getInputValue(field, related, text)
}

/**
 * The data of the form that is `event.currentTarget`: each named field's value, converted as
 * form-data-utils converts it (numbers, dates, checkboxes, radios, selects and files), with a
 * submit event's submitter included.
 */
export function dataFrom(event: {
  currentTarget: EventTarget | null
  submitter?: HTMLElement | null
}): NativeFormData {
  const form = event.currentTarget
  if (!(form instanceof HTMLFormElement)) {
    throw new Error('dataFromEvent: the event’s currentTarget must be a <form>')
  }
  const submitter = event.submitter ?? null
  const data: NativeFormData = Object.fromEntries(new FormData(form, submitter).entries())

  for (const field of form.elements) {
    const name = field.getAttribute('name')
    if (!name) continue

    if (field instanceof HTMLButtonElement) {
      if (field === submitter) data[name] = field.value || null
      continue
    }

    // Not `in`, which finds the names every object inherits, such as `constructor`.
    if (!Object.hasOwn(data, name)) data[name] = null

    data[name] = convert(form, field, name, data[name])
  }
  return data
}
