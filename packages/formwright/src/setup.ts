import {
  registerControl,
  registerLayout,
  setDefaultLayout,
  type ControlComponent,
  type ControlSignature,
  type ItemOf,
  type MaxArgs,
  type OptionArgs,
  type OwnArgs,
  type RangeArgs,
} from '@ember-formwright/ember'
import { CheckboxControl, type CheckboxControlSignature } from './controls/checkbox.gts'
import {
  CheckboxGroupControl,
  type CheckboxGroupControlSignature,
} from './controls/checkbox-group.gts'
import { ComboboxControl, type ComboboxControlSignature } from './controls/combobox.gts'
import { CurrencyControl, type CurrencyControlSignature } from './controls/currency.gts'
import { DatePickerControl, type DatePickerControlSignature } from './controls/date-picker.gts'
import { InputControl, type InputControlSignature } from './controls/input.gts'
import { InputOTPControl, type InputOTPControlSignature } from './controls/input-otp.gts'
import {
  NativeSelectControl,
  type NativeSelectControlSignature,
} from './controls/native-select.gts'
import { RadioGroupControl, type RadioGroupControlSignature } from './controls/radio-group.gts'
import { RatingControl, type RatingControlSignature } from './controls/rating.gts'
import { SelectControl, type SelectControlSignature } from './controls/select.gts'
import { SliderControl, type SliderControlSignature } from './controls/slider.gts'
import { SwitchControl, type SwitchControlSignature } from './controls/switch.gts'
import { TextareaControl, type TextareaControlSignature } from './controls/textarea.gts'
import { ToggleControl, type ToggleControlSignature } from './controls/toggle.gts'
import { ToggleGroupControl, type ToggleGroupControlSignature } from './controls/toggle-group.gts'
import { JoineryFieldLayout } from './layout.gts'

/** A control's own args, but the options: a choice control gets them typed for its path. */
type OwnChoiceArgs<S extends { Args: object }> = Omit<OwnArgs<S>, keyof OptionArgs>

/** The own args of Joinery's Input for a text type: a length cap, but no bounds. */
type TextInputArgs = Omit<OwnArgs<InputControlSignature>, keyof RangeArgs>

/** The own args of Joinery's Input for a number or a date type: bounds, but no length cap. */
type RangeInputArgs = Omit<OwnArgs<InputControlSignature>, 'maxLength'>

type TextInput = ControlSignature<string, TextInputArgs, HTMLInputElement>
type DateInput = ControlSignature<string, RangeInputArgs, HTMLInputElement>

/** What a control stores whose value is a list on a list path, and one value on another path. */
type OneOrList<T, One> = T extends readonly unknown[] ? ItemOf<T>[] : One

/** What one option of such a control is: an item of a list path, else what the path holds. */
type ChoiceOf<T> = T extends readonly unknown[] ? ItemOf<T> : NonNullable<T>

/**
 * Joinery's controls by name, for Glint: `registerJoineryControls()`'s names, each with the
 * value its component stores and the args it takes. A name here replaces Formwright's own, so
 * a field checks the args of Joinery's component (`<field.Control @rows={{6}} />` on a
 * `textarea`). With `except` or `only`, the names you leave out keep these types.
 */
declare module '@ember-formwright/ember' {
  interface FormwrightControls {
    input: TextInput
    text: TextInput
    email: TextInput
    password: TextInput
    search: TextInput
    tel: TextInput
    url: TextInput
    color: TextInput
    date: DateInput
    datetime: DateInput
    time: DateInput
    /** Emptying it stores null. */
    number: ControlSignature<number | null, RangeInputArgs, HTMLInputElement>
    textarea: ControlSignature<string, OwnArgs<TextareaControlSignature>, HTMLTextAreaElement>
    currency: ControlSignature<number | null, OwnArgs<CurrencyControlSignature>, HTMLElement>
    checkbox: ControlSignature<boolean, OwnArgs<CheckboxControlSignature>, HTMLButtonElement>
    switch: ControlSignature<boolean, OwnArgs<SwitchControlSignature>, HTMLButtonElement>
    toggle: ControlSignature<boolean, OwnArgs<ToggleControlSignature>, HTMLButtonElement>
    rating: ControlSignature<number | null, OwnArgs<RatingControlSignature>, HTMLFieldSetElement>
    'input-otp': ControlSignature<string, OwnArgs<InputOTPControlSignature>, HTMLInputElement>
    'date-picker': ControlSignature<
      Date | null,
      OwnArgs<DatePickerControlSignature>,
      HTMLButtonElement | HTMLAnchorElement
    >
  }

  interface FormwrightChoiceControls<T> {
    /** Clearing the choice stores null. */
    select: ControlSignature<
      NonNullable<T> | null,
      OwnChoiceArgs<SelectControlSignature> & OptionArgs<NonNullable<T>>,
      HTMLButtonElement
    >
    /** Picking the blank option stores null. */
    'native-select': ControlSignature<
      NonNullable<T> | null,
      OwnChoiceArgs<NativeSelectControlSignature> & OptionArgs<NonNullable<T>>,
      HTMLSelectElement
    >
    /** Clearing the choice stores null. */
    combobox: ControlSignature<
      NonNullable<T> | null,
      OwnChoiceArgs<ComboboxControlSignature> & OptionArgs<NonNullable<T>>,
      HTMLInputElement
    >
    radio: ControlSignature<
      NonNullable<T>,
      OwnChoiceArgs<RadioGroupControlSignature> & OptionArgs<NonNullable<T>>,
      HTMLDivElement
    >
    'checkbox-group': ControlSignature<
      ItemOf<T>[],
      Omit<OwnChoiceArgs<CheckboxGroupControlSignature>, 'max'> & OptionArgs<ItemOf<T>> & MaxArgs,
      HTMLElement
    >
    /** A list on a list path (several items can be pressed), else one option or null. */
    'toggle-group': ControlSignature<
      OneOrList<T, NonNullable<T> | null>,
      OwnChoiceArgs<ToggleGroupControlSignature> & OptionArgs<ChoiceOf<T>>,
      HTMLDivElement
    >
    /** A list of numbers on a list path (one thumb each), else a number. */
    slider: ControlSignature<OneOrList<T, number>, OwnArgs<SliderControlSignature>, HTMLElement>
    range: ControlSignature<OneOrList<T, number>, OwnArgs<SliderControlSignature>, HTMLElement>
  }
}

/**
 * Joinery's inputs, by the Formwright control name each registers as (all but FileDrop, which
 * keeps no value: it hands each drop to a callback). Formwright's own names
 * (`input` and its types, `textarea`, `select`, `radio`, `checkbox`, `checkbox-group`,
 * `currency`, `range`) get Joinery's component; the rest are new.
 */
export const joineryControls: Readonly<Record<string, ControlComponent>> = Object.freeze({
  input: InputControl,
  text: InputControl,
  email: InputControl,
  password: InputControl,
  search: InputControl,
  tel: InputControl,
  url: InputControl,
  color: InputControl,
  date: InputControl,
  datetime: InputControl,
  time: InputControl,
  number: InputControl,
  textarea: TextareaControl,
  currency: CurrencyControl,
  select: SelectControl,
  'native-select': NativeSelectControl,
  combobox: ComboboxControl,
  checkbox: CheckboxControl,
  'checkbox-group': CheckboxGroupControl,
  radio: RadioGroupControl,
  switch: SwitchControl,
  toggle: ToggleControl,
  'toggle-group': ToggleGroupControl,
  slider: SliderControl,
  range: SliderControl,
  rating: RatingControl,
  'input-otp': InputOTPControl,
  'date-picker': DatePickerControl,
})

/** The controls made of several choices: their field is a `FieldSet` under a legend. */
export const joineryGroupControls: ReadonlySet<string> = new Set([
  'radio',
  'checkbox-group',
  'toggle-group',
])

/** Which of Joinery's controls `registerJoineryControls()` registers. */
export interface RegisterJoineryControlsOptions {
  /** Register only these names. */
  only?: readonly string[]
  /** Register every name but these, to keep Formwright's own (`except: ['select']`). */
  except?: readonly string[]
}

/**
 * Registers Joinery's inputs as Formwright controls (see `joineryControls`), for every form.
 * Formwright's own names then render Joinery's components: `@control="select"` is Joinery's
 * Select. Call it once, at boot (`setupJoineryForms()` does).
 */
export function registerJoineryControls(options: RegisterJoineryControlsOptions = {}): void {
  for (const [name, control] of Object.entries(joineryControls)) {
    if (options.only && !options.only.includes(name)) continue
    if (options.except?.includes(name)) continue
    registerControl(name, control, { group: joineryGroupControls.has(name) })
  }
}

/** Joinery's field layout, horizontal whatever the control. */
export class HorizontalFieldLayout extends JoineryFieldLayout {
  override get orientation(): 'horizontal' {
    return 'horizontal'
  }
}

/** Joinery's field layout, responsive: stacked until its FieldGroup is 28rem wide. */
export class ResponsiveFieldLayout extends JoineryFieldLayout {
  override get orientation(): 'responsive' {
    return 'responsive'
  }
}

/** Joinery's field layout, stacked whatever the control. */
export class VerticalFieldLayout extends JoineryFieldLayout {
  override get orientation(): 'vertical' {
    return 'vertical'
  }
}

/**
 * Makes Joinery's field layout available to every form: `@layout="joinery"` (each control's
 * own orientation), `"joinery-vertical"`, `"joinery-horizontal"` and `"joinery-responsive"`.
 */
export function registerJoineryLayouts(): void {
  registerLayout('joinery', JoineryFieldLayout)
  registerLayout('joinery-vertical', VerticalFieldLayout)
  registerLayout('joinery-horizontal', HorizontalFieldLayout)
  registerLayout('joinery-responsive', ResponsiveFieldLayout)
}

/**
 * Sets Formwright up to render Joinery: registers every Joinery control and layout, and makes
 * `joinery` the layout every field uses unless it or its form has a `@layout`. Call it once, at
 * boot, e.g. in app.ts.
 *
 *   import { setupJoineryForms } from '@ember-joinery/formwright'
 *   setupJoineryForms()
 */
export function setupJoineryForms(options: RegisterJoineryControlsOptions = {}): void {
  registerJoineryControls(options)
  registerJoineryLayouts()
  setDefaultLayout('joinery')
}
