# Testing

Describe each form once as a Formwright `FormHarness`, as Formwright's own guide does. Declare its
fields with `@field` and the harness for each control. `@ember-joinery/formwright/test-support` has
a field harness for each Joinery control. Each one uses Formwright's `FieldHarness` as its base, and
drives the control through Joinery's own harness. The package also has `@form`. It declares a form
inside a Joinery harness, such as a dialog's or a card's.

```ts
import { FormHarness, field } from '@ember-formwright/test-support'
import { InputFieldHarness, SelectFieldHarness } from '@ember-joinery/formwright/test-support'

class LanguageForm extends FormHarness {
  static formName = 'language-preferences'
  @field(InputFieldHarness) declare name: InputFieldHarness
  @field(SelectFieldHarness) declare language: SelectFieldHarness
}

const form = new LanguageForm()
await form.language.select('fr')
await form.submit()
await form.name.read('errors').should.eql(['Enter your name.'])
```

## In a Joinery component

`@form` declares a Formwright form inside a Joinery harness, as `@child` declares a component.
It follows the component's portalled and top-layer parts, so it finds the form in a dialog's
content:

<Example @name="formwright-dialog" @title="Dialog" />

```ts
import { ButtonHarness, DialogHarness, child } from '@ember-joinery/test-support'
import { form } from '@ember-joinery/formwright/test-support'

class EditProfile extends DialogHarness {
  static named = 'edit-profile'
  @child(ButtonHarness, 'save') declare save: ButtonHarness
  @form(ProfileForm, 'profile') declare profile: ProfileForm
}

await dialog.open()
await dialog.profile.name.fillIn('Ada Lovelace')
await dialog.save.click()
```

The form is the one named `name` (its `@name`). With no name, it is the form of the class's
`static formName`, else the first form inside the component. Joinery creates each form harness the
first time that you read it, and then keeps it. `findForm(harness, ProfileForm)` makes a one-off
harness. To nest one Formwright form in another, use Formwright's own `@form` on the `FormHarness`.

## Field harnesses

| Harness                     | Controls                          | Adds                                                                                                                     |
| --------------------------- | --------------------------------- | ------------------------------------------------------------------------------------------------------------------------ |
| `InputFieldHarness`         | `input` and its types, `textarea` | Formwright's `InputHarness` (`fillIn`, `value`), `placeholder`                                                           |
| `NumberFieldHarness`        | `number`                          | Formwright's `NumberHarness` (`fillIn(n)`, `value`)                                                                      |
| `NativeSelectFieldHarness`  | `native-select`                   | Formwright's `SelectHarness` (`select(key)`, `value`, `options`), `text`, `optionText(key)`                              |
| `SelectFieldHarness`        | `select`                          | `value`, `text`, `options`, `isOpen`, `open()`, `select(key)`, `selectHarness`                                           |
| `ComboboxFieldHarness`      | `combobox`                        | `value`, `items`, `itemTexts`, `open()`, `typeIn(text)`, `select(label)`, `clear()`, `combobox`                          |
| `CheckboxFieldHarness`      | `checkbox`                        | `value`, `check()`, `uncheck()`, `toggle()`, `checkbox`                                                                  |
| `SwitchFieldHarness`        | `switch`                          | `value`, `check()`, `uncheck()`, `toggle()`, `switch`                                                                    |
| `ToggleFieldHarness`        | `toggle`                          | `value`, `toggle()`, `toggleButton`                                                                                      |
| `CheckboxGroupFieldHarness` | `checkbox-group`                  | `value`, `options`, `select(keys)`, `toggle(key)`, `isOptionDisabled(key)`, `optionLabel(key)`, `optionDescription(key)` |
| `RadioGroupFieldHarness`    | `radio`                           | `value`, `options`, `select(key)`, `radioGroup`, `optionLabel(key)`, `optionDescription(key)`                            |
| `ToggleGroupFieldHarness`   | `toggle-group`                    | `value`, `options`, `select(keys)`, `toggle(key)`, `toggleGroup`                                                         |
| `SliderFieldHarness`        | `slider`, `range`                 | `value`, `press(key, thumb?)`, `slideTo(percent)`, `slider`                                                              |
| `RatingFieldHarness`        | `rating`                          | `value`, `options`, `stars`, `select(value)`, `press(key)`, `focus()`, `rating`                                          |
| `InputOTPFieldHarness`      | `input-otp`                       | `value`, `isComplete`, `fillIn(code)`, `typeIn(text)`, `paste(text)`, `otp`                                              |
| `DatePickerFieldHarness`    | `date-picker`                     | `text`, `isEmpty`, `pick(day)`, `datePicker`                                                                             |

The option readers read both forms: what the accessors write, and what a control's block
writes. `optionLabel(key)` reads the name of a radio or a checkbox, and `optionDescription(key)`
the text under it. `itemTexts` reads what each combobox item shows, and `optionText(key)` what a
native select's option shows.

Every one is a `FieldHarness`, so it has Formwright's `label`, `hint`, `errors`, `isInvalid`,
`isDirty`, `isRequired`, `isDisabled` and `control` too. Each member named after a component is
Joinery's own harness for it: `checkbox`, `radioGroup`, `slider`, `rating` and others. Use it to
read and do more than the field can: `form.plan.radioGroup.press('ArrowDown')`. The Select's member
is `selectHarness`, because Formwright uses `select(key)` to choose an option. Formwright's
`CurrencyHarness` drives a `currency` field.

Each harness checks that it points at its own kind of control. For example, `SelectFieldHarness` on
a `switch` field fails with a message that says so.

## Moving from Formwright's harnesses

After `setupJoineryForms()`, a form's templates need no change, but its tests can need a change.
Where Joinery's control is not a native one, Formwright's harness for it cannot drive it. Each
Joinery harness that replaces a Formwright harness reads and acts as that harness does. Thus, you
change only the class name:

| Formwright's harness   | Field                             | After `setupJoineryForms()`                                      | Use instead                                                                   |
| ---------------------- | --------------------------------- | ---------------------------------------------------------------- | ----------------------------------------------------------------------------- |
| `InputHarness`         | `input` and its types, `textarea` | Works: Joinery's Input and Textarea are native                   | It, or `InputFieldHarness` (adds `placeholder`)                               |
| `NumberHarness`        | `number`                          | Works: a native `<input type="number">`                          | It, or `NumberFieldHarness`                                                   |
| `NumberHarness`        | `range`                           | Fails: a `range` field is a Slider, with no input to fill in     | `SliderFieldHarness`: `press(key)`, `slideTo(percent)`; its `value` is a list |
| `CurrencyHarness`      | `currency`                        | Works: Formwright's own control, drawn as Joinery's Input        | It                                                                            |
| `SelectHarness`        | `select`                          | Fails: Joinery's Select is a button and a list, not a `<select>` | `SelectFieldHarness`: `select(key)`, `value`, `options`                       |
| `RadioHarness`         | `radio`                           | Fails: it reads native radios' `checked`; Joinery's are buttons  | `RadioGroupFieldHarness`: `select(key)`, `value`, `options`                   |
| `CheckboxHarness`      | `checkbox`                        | Fails: Joinery's Checkbox is a `role="checkbox"` button          | `CheckboxFieldHarness`: `check()`, `uncheck()`, `toggle()`, `value`           |
| `CheckboxGroupHarness` | `checkbox-group`                  | Fails: as for a checkbox                                         | `CheckboxGroupFieldHarness`: `select(keys)`, `toggle(key)`, `value`           |

To keep one of Formwright's controls, and its harness, leave it out of Joinery's
(`setupJoineryForms({ except: ['select'] })`; see [Controls](/formwright/controls.md)).
A `native-select` field is a native `<select>` (Joinery's Native Select), so
`NativeSelectFieldHarness` is Formwright's `SelectHarness` pointed at it.
