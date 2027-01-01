import { module, test } from 'qunit'
import { flexAlignment, setupRenderingTest } from 'test-app/tests/helpers'
import { rendering } from 'test-app/tests/helpers/rendering'
import { render, rerender } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { htmlSafe } from '@ember/template'
import { array, hash } from '@ember/helper'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  Checkbox,
  Field,
  FieldContent,
  FieldDescription,
  FieldError,
  FieldGroup,
  FieldLabel,
  FieldLegend,
  FieldSeparator,
  FieldSet,
  FieldTitle,
  Input,
  RadioGroup,
  Switch,
  asField,
  asFieldContent,
  asFieldDescription,
  asFieldGroup,
  asFieldLabel,
  asFieldLegend,
  asFieldSet,
  asFieldTitle,
  fieldAttributes,
  fieldClasses,
  fieldErrorMessages,
  fieldLabelClasses,
} from '@ember-joinery/ember'
import {
  CheckboxHarness,
  FieldGroupHarness,
  FieldHarness,
  FieldSetHarness,
  InputHarness,
  LabelHarness,
  RadioGroupHarness,
  SwitchHarness,
  tab,
  the,
} from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import {
  ErrorListFieldHarness,
  SeparatorGroupHarness,
} from 'test-app/tests/helpers/harnesses/components/field'

/** A colour as the browser resolves it, for comparing with a token. */
function resolved(color: string): string {
  const probe = document.createElement('span')
  probe.style.color = color
  document.getElementById('ember-testing')!.append(probe)
  const value = getComputedStyle(probe).color
  probe.remove()
  return value
}

const style = (element: Element) => getComputedStyle(element)

const widthOf = (width: number) => htmlSafe(`width: ${width}px`)

module('Integration | components | field', function (hooks) {
  setupRenderingTest(hooks)

  test("each part renders upstream's element, classes and slots", async function () {
    await render(
      <template>
        <FieldSet @name="profile">
          <FieldLegend>Profile</FieldLegend>
          <FieldDescription>This appears on invoices and emails.</FieldDescription>
          <FieldGroup @name="fields">
            <Field @name="name">
              <FieldLabel @name="name-label" for="name">Full name</FieldLabel>
              <Input id="name" autocomplete="off" placeholder="Evil Rabbit" />
              <FieldDescription>This appears on invoices and emails.</FieldDescription>
            </Field>
            <FieldSeparator />
            <Field @name="username" @invalid={{true}}>
              <FieldLabel for="username">Username</FieldLabel>
              <Input id="username" autocomplete="off" aria-invalid="true" />
              <FieldError>Choose another username.</FieldError>
            </Field>
            <FieldSeparator>Or</FieldSeparator>
            <Field @name="newsletter" @orientation="horizontal">
              <Switch id="newsletter" />
              <FieldContent>
                <FieldTitle>Newsletter</FieldTitle>
                <FieldLabel for="newsletter">Subscribe to the newsletter</FieldLabel>
              </FieldContent>
            </Field>
          </FieldGroup>
        </FieldSet>
      </template>,
    )
    const profile = new FieldSetHarness('profile')
    await profile.tagNameOf('element').should.equal('fieldset')
    await profile.classesOf('element').should.include('jn-field-set')
    await profile.attributeOf('element', 'data-slot').should.equal('field-set')
    await profile.attributeOf('element', 'data-test-jn').should.equal('field-set')
    await profile.tagNameOf(profile.part('legend')).should.equal('legend')
    await profile.classesOf(profile.part('legend')).should.include('jn-field-legend')
    await profile.attributeOf(profile.part('legend'), 'data-slot').should.equal('field-legend')
    await profile.attributeOf(profile.part('legend'), 'data-variant').should.equal('legend')
    await profile.tagNameOf(profile.part('description')).should.equal('p')
    await profile.classesOf(profile.part('description')).should.include('jn-field-description')
    await profile
      .attributeOf(profile.part('description'), 'data-slot')
      .should.equal('field-description')

    const group = new SeparatorGroupHarness('fields')
    await group.tagNameOf('element').should.equal('div')
    await group.classesOf('element').should.include('jn-field-group')
    // the marker upstream's fields' container queries look for
    await group.classesOf('element').should.include('group/field-group')
    await group.attributeOf('element', 'data-slot').should.equal('field-group')

    const name = new FieldHarness('name')
    await name.tagNameOf('element').should.equal('div')
    await name.attributeOf('element', 'role').should.equal('group')
    await name.classesOf('element').should.include('jn-field')
    await name.classesOf('element').should.include('group/field')
    await name.classesOf('element').should.include('jn-field-orientation-vertical')
    await name.attributeOf('element', 'data-slot').should.equal('field')
    await name.attributeOf('element', 'data-orientation').should.equal('vertical')
    await name.attributeOf('element', 'data-invalid').should.be.null()
    await name.attributeOf('element', 'data-disabled').should.be.null()
    await new LabelHarness('name-label').tagNameOf('element').should.equal('label')
    // a field label is a Label
    await new LabelHarness('name-label').classesOf('element').should.include('jn-label')
    await new LabelHarness('name-label').classesOf('element').should.include('jn-field-label')
    await new LabelHarness('name-label').classesOf('element').should.include('group/field-label')
    await new LabelHarness('name-label').classesOf('element').should.include('peer/field-label')
    await new LabelHarness('name-label')
      .attributeOf('element', 'data-slot')
      .should.equal('field-label')
    await new LabelHarness('name-label')
      .attributeOf('element', 'data-test-jn')
      .should.equal('label')

    const username = new FieldHarness('username')
    await username.attributeOf('element', 'data-invalid').should.equal('true')
    await username.tagNameOf('errorElement').should.equal('div')
    await username.classesOf('errorElement').should.include('jn-field-error')
    await username.attributeOf('errorElement', 'role').should.equal('alert')
    await username.attributeOf('errorElement', 'data-slot').should.equal('field-error')

    const plain = group.parts('separator')[0]!
    const labelled = group.parts('separator')[1]!
    await group.classesOf(plain).should.include('jn-field-separator')
    await group.attributeOf(plain, 'data-slot').should.equal('field-separator')
    await group.attributeOf(plain, 'data-content').should.equal('false')
    await group.classesOf(group.lineOf(plain)).should.include('jn-field-separator-line')
    await group.locate(group.contentOf(plain)).should.be.absent()
    await group.attributeOf(labelled, 'data-content').should.equal('true')
    await group.tagNameOf(group.contentOf(labelled)).should.equal('span')
    await group.classesOf(group.contentOf(labelled)).should.include('jn-field-separator-content')
    await group.textOf(group.contentOf(labelled)).should.equal('Or')

    const newsletter = new FieldHarness('newsletter')
    await newsletter.classesOf('element').should.include('jn-field-orientation-horizontal')
    await newsletter.attributeOf('element', 'data-orientation').should.equal('horizontal')
    await newsletter.classesOf('content').should.include('jn-field-content')
    await newsletter.classesOf('content').should.include('group/field-content')
    await newsletter.attributeOf('content', 'data-slot').should.equal('field-content')
    await newsletter.classesOf(newsletter.part('title')).should.include('jn-field-title')
    // upstream's title shares the label's slot
    await newsletter.attributeOf(newsletter.part('title'), 'data-slot').should.equal('field-label')
    await a11yAudit()
  })

  test('its style sheet lays fields out, without Tailwind', async function () {
    await render(
      <template>
        <div style="width: 320px">
          <FieldGroup @name="group">
            <FieldSet @name="set">
              <FieldLegend>Payment Method</FieldLegend>
              <FieldDescription>All transactions are secure and encrypted</FieldDescription>
              <FieldGroup data-slot="checkbox-group">
                <Field @name="vertical">
                  <FieldLabel for="card">Name on Card</FieldLabel>
                  <Input id="card" />
                </Field>
                <Field @name="horizontal" @orientation="horizontal">
                  <Checkbox id="same" />
                  <FieldLabel for="same">Same as shipping address</FieldLabel>
                </Field>
              </FieldGroup>
            </FieldSet>
            <FieldSet @name="choices">
              <FieldLegend @variant="label">Show these items</FieldLegend>
            </FieldSet>
            <Field @name="invalid" @invalid={{true}}>
              <FieldLabel for="email">Email</FieldLabel>
              <Input id="email" aria-invalid="true" />
              <FieldError>Enter a valid email address.</FieldError>
            </Field>
            <Field @name="disabled" @disabled={{true}}>
              <FieldLabel for="off">Off</FieldLabel>
              <Input id="off" disabled />
            </Field>
          </FieldGroup>
        </div>
      </template>,
    )
    const group = style(new FieldGroupHarness('group').element)
    await the(group.display).should.equal('flex')
    await the(group.flexDirection).should.equal('column')
    // gap-5
    await the(group.rowGap).should.equal('20px')
    // w-full
    await the(group.width).should.equal('320px')
    // @container/field-group
    await the(group.containerType).should.equal('inline-size')
    await the(group.containerName).should.equal('field-group')

    const set = new FieldSetHarness('set')
    await set.styleOf('element', 'flex-direction').should.equal('column')
    // has-[>[data-slot=checkbox-group]]:gap-3, not gap-4
    await set.styleOf('element', 'row-gap').should.equal('12px')
    // gap-4
    await the(style(new FieldSetHarness('choices').element).rowGap).should.equal('16px')
    const legend = style(set.part('legend'))
    // data-[variant=legend]:text-base
    await the(legend.fontSize).should.equal('16px')
    // font-medium
    await the(legend.fontWeight).should.equal('500')
    // mb-1.5
    await the(legend.marginBottom).should.equal('6px')
    const description = style(set.part('description'))
    // text-sm
    await the(description.fontSize).should.equal('14px')
    await the(description.color).should.equal(resolved('var(--muted-foreground)'))
    // [[data-variant=legend]+&]:-mt-1.5 after a legend, over nth-last-2:-mt-1
    await the(description.marginTop).should.equal('-6px')
    const checkboxes = set.find(FieldGroupHarness).element
    // data-[slot=checkbox-group]:gap-3
    await the(style(checkboxes).rowGap).should.equal('12px')
    // data-[variant=label]:text-sm
    await the(style(new FieldSetHarness('choices').part('legend')).fontSize).should.equal('14px')

    const vertical = new FieldHarness('vertical')
    await vertical.styleOf('element', 'flex-direction').should.equal('column')
    // gap-2
    await vertical.styleOf('element', 'row-gap').should.equal('8px')
    // *:w-full
    await the(vertical.find(InputHarness).element.offsetWidth).should.equal(320)
    // *:w-full wins over the field label's own w-fit, as upstream's does
    await the(vertical.labelElement!.offsetWidth).should.equal(320)
    const label = style(vertical.labelElement!)
    // the label's text-sm
    await the(label.fontSize).should.equal('14px')
    // the label's font-medium
    await the(label.fontWeight).should.equal('500')
    // the field label's leading-snug wins
    await the(label.lineHeight).should.equal('19.25px')

    const horizontal = new FieldHarness('horizontal')
    await horizontal.styleOf('element', 'flex-direction').should.equal('row')
    await horizontal.styleOf('element', 'align-items').should.equal('center')
    // *:data-[slot=field-label]:flex-auto
    await horizontal.styleOf('labelElement', 'flex-grow').should.equal('1')

    const invalid = new FieldHarness('invalid')
    await invalid.styleOf('element', 'color').should.equal(resolved('var(--destructive)'))
    const error = style(invalid.errorElement!)
    await the(error.color).should.equal(resolved('var(--destructive)'))
    // text-sm
    await the(error.fontSize).should.equal('14px')
    // font-normal
    await the(error.fontWeight).should.equal('400')

    const disabled = new FieldHarness('disabled')
    // group-data-[disabled=true]/field:opacity-50
    await disabled.styleOf('labelElement', 'opacity').should.equal('0.5')
    await vertical.styleOf('labelElement', 'opacity').should.equal('1')
    await a11yAudit()
  })

  test("a vertical field stretches its children, but not past a width of a child's own variant", async function () {
    await render(
      <template>
        <div style="width: 320px">
          <Field @name="vertical">
            <FieldLabel for="notify">Notifications</FieldLabel>
            <Switch id="notify" />
            <Switch id="compact" @size="sm" aria-label="Compact" />
            <Input id="email" aria-label="Email" />
          </Field>
          <Field @name="responsive" @orientation="responsive">
            <Switch id="beta" aria-label="Beta" />
          </Field>
        </div>
      </template>,
    )
    const vertical = new FieldHarness('vertical')
    const [notify, compact] = vertical.findAll(SwitchHarness)
    // *:w-full over w-fit
    await the(vertical.labelElement!.offsetWidth).should.equal(320)
    await the(vertical.find(InputHarness).element.offsetWidth).should.equal(320)
    // data-[size=default]:w-[32px] wins over *:w-full, as upstream’s does
    await the(notify!.element.offsetWidth).should.equal(32)
    // data-[size=sm]:w-[24px]
    await the(compact!.element.offsetWidth).should.equal(24)
    // in a responsive field too
    await the(new FieldHarness('responsive').find(SwitchHarness).element.offsetWidth).should.equal(
      32,
    )
    await a11yAudit()
  })

  test('a responsive field lays out by the width of its field group', async function () {
    class State {
      @tracked width = 600
    }
    const state = new State()
    await render(
      <template>
        <div style={{widthOf state.width}}>
          <FieldGroup>
            <Field @name="name" @orientation="responsive">
              <FieldContent>
                <FieldLabel for="name">Name</FieldLabel>
                <FieldDescription>Provide your full name for identification</FieldDescription>
              </FieldContent>
              <Input id="name" />
            </Field>
          </FieldGroup>
        </div>
      </template>,
    )
    const field = new FieldHarness('name')
    await field.read('orientation').should.equal('responsive')
    // @md/field-group:flex-row
    await field.styleOf('element', 'flex-direction').should.equal('row')
    const input = field.find(InputHarness).element
    // @md/field-group:*:w-auto: the input's own w-full gives way to its content's width
    await the(input.offsetWidth).should.be.below(300)
    // beside its content
    await the(flexAlignment(style(field.element).alignItems)).should.equal('flex-start')
    state.width = 400
    await rerender()
    // under 28rem it stacks
    await field.styleOf('element', 'flex-direction').should.equal('column')
    await a11yAudit()
  })

  test('FieldError shows its block, one message, or a list of distinct ones', async function () {
    class State {
      @tracked errors: Array<{ message?: string } | undefined> = []
    }
    const state = new State()
    await render(
      <template>
        <Field @name="block">
          <FieldLabel for="a">A</FieldLabel>
          <Input id="a" />
          <FieldError @errors={{array (hash message="Ignored")}}>Choose another.</FieldError>
        </Field>
        <Field @name="list">
          <FieldLabel for="b">B</FieldLabel>
          <Input id="b" />
          <FieldError @errors={{state.errors}} />
        </Field>
      </template>,
    )
    // the block wins
    await the(new FieldHarness('block').error).should.equal('Choose another.')

    const list = new ErrorListFieldHarness('list')
    // nothing renders without errors
    await list.read('errorElement').should.be.null()
    await list.read('errors').should.eql([])

    state.errors = [{ message: 'Too short.' }, { message: 'Too short.' }]
    await rerender()
    // a repeated message shows once
    await list.read('error').should.equal('Too short.')
    // one message is plain text
    await list.locate('errorList').should.be.absent()

    state.errors = [{ message: 'Too short.' }, undefined, { message: 'Needs a digit.' }]
    await rerender()
    await list.classesOf('errorList').should.include('jn-field-error-list')
    await list.read('errors').should.eql(['Too short.', 'Needs a digit.'])
    const items = style(list.errorList!)
    // list-disc
    await the(items.listStyleType).should.equal('disc')
    // ms-4
    await the(items.marginInlineStart).should.equal('16px')
    // gap-1
    await the(items.rowGap).should.equal('4px')

    state.errors = [undefined]
    await rerender()
    // an error with no message shows nothing
    await list.read('errorElement').should.be.null()
    await a11yAudit()
  })

  test('fieldErrorMessages() keeps one of each message, in order', async function () {
    await the(fieldErrorMessages(undefined)).should.eql([])
    await the(
      fieldErrorMessages([{ message: 'a' }, { message: 'b' }, { message: 'a' }]),
    ).should.eql(['a', 'b'])
    await the(fieldErrorMessages([undefined, {}])).should.eql([undefined])
  })

  test('a choice card: a field inside its label, highlighted while checked and focused', async function () {
    await render(
      <template>
        <RadioGroup @name="env" @defaultValue="kubernetes" as |group|>
          <FieldLabel @name="kubernetes" for="kubernetes">
            <Field @name="kubernetes" @orientation="horizontal">
              <FieldContent>
                <FieldTitle id="kubernetes-title">Kubernetes</FieldTitle>
                <FieldDescription>Run GPU workloads on a K8s cluster.</FieldDescription>
              </FieldContent>
              {{! axe can't name it through the field's role="group" inside its label }}
              <group.Item @value="kubernetes" id="kubernetes" aria-labelledby="kubernetes-title" />
            </Field>
          </FieldLabel>
          <FieldLabel @name="vm" for="vm">
            <Field @name="vm" @orientation="horizontal">
              <FieldContent>
                <FieldTitle id="vm-title">Virtual Machine</FieldTitle>
                <FieldDescription>Access a cluster to run GPU workloads.</FieldDescription>
              </FieldContent>
              <group.Item @value="vm" id="vm" aria-labelledby="vm-title" />
            </Field>
          </FieldLabel>
        </RadioGroup>
      </template>,
    )
    const env = new RadioGroupHarness('env')
    // items inside a field are still the group's
    await env.read('options').should.eql(['kubernetes', 'vm'])
    await env.read('value').should.equal('kubernetes')

    const chosen = style(new LabelHarness('kubernetes').element)
    const other = style(new LabelHarness('vm').element)
    // has-[>[data-slot=field]]:border
    await the(chosen.borderTopWidth).should.equal('1px')
    // has-[>[data-slot=field]]:rounded-lg
    await the(chosen.borderTopLeftRadius).should.equal('10px')
    // has-[>[data-slot=field]]:flex-col
    await the(chosen.flexDirection).should.equal('column')
    // has-data-checked:bg-*
    await the(chosen.backgroundColor).should.not.equal(other.backgroundColor)
    // *:data-[slot=field]:p-2.5
    await the(style(new FieldHarness('kubernetes').element).paddingTop).should.equal('10px')

    const vm = new FieldHarness('vm')
    // its title is its label
    await vm.read('label').should.equal('Virtual Machine')
    await vm.read('title').should.equal('Virtual Machine')
    await vm.read('description').should.equal('Access a cluster to run GPU workloads.')

    await tab()
    // Tab reaches the chosen card
    await env.isFocusedAt(env.item('kubernetes')).should.be.true()
    const focused = style(new LabelHarness('kubernetes').element)
    // has-[:focus-visible]:ring-3
    await the(focused.boxShadow).should.not.equal('none')
    await the(focused.borderTopColor).should.equal(resolved('var(--ring)'))

    await new LabelHarness('vm').locate().click()
    // a press anywhere on the card chooses it
    await env.read('value').should.equal('vm')
    await a11yAudit()
  })

  test("a field's label passes a press to its control, and the harness reads the field", async function () {
    await render(
      <template>
        <FieldGroup @name="prefs">
          <FieldSet @name="desktop" disabled>
            <FieldLegend @variant="label">Show these items on the desktop</FieldLegend>
            <FieldDescription>Select the items you want to show on the desktop.</FieldDescription>
            <Field @name="disks" @orientation="horizontal">
              <Checkbox id="disks" />
              <FieldLabel for="disks">Hard disks</FieldLabel>
            </Field>
          </FieldSet>
          <FieldSeparator />
          <Field @name="sync" @orientation="horizontal" @disabled={{true}}>
            <Checkbox id="sync" @defaultChecked={{true}} />
            <FieldContent>
              <FieldLabel for="sync">Sync Desktop &amp; Documents folders</FieldLabel>
              <FieldDescription>Your folders are being synced with iCloud Drive.</FieldDescription>
              <FieldDescription>You can access them from other devices.</FieldDescription>
            </FieldContent>
          </Field>
          <FieldSeparator>Or continue with</FieldSeparator>
          <Field @name="email" @invalid={{true}}>
            <FieldLabel for="email">Email</FieldLabel>
            <Input id="email" aria-invalid="true" />
            <FieldError>Enter a valid email address.</FieldError>
          </Field>
        </FieldGroup>
      </template>,
    )
    const prefs = new FieldGroupHarness('prefs')
    await the(prefs.fields.map(field => field.label)).should.eql([
      'Hard disks',
      'Sync Desktop & Documents folders',
      'Email',
    ])
    await the(prefs.fieldSets).should.have.length(1)
    await prefs.read('separators').should.eql(['', 'Or continue with'])

    const desktop = new FieldSetHarness('desktop')
    await desktop.read('legend').should.equal('Show these items on the desktop')
    await desktop.read('legendVariant').should.equal('label')
    await desktop
      .read('description')
      .should.equal('Select the items you want to show on the desktop.')
    await the(desktop.fields.map(field => field.label)).should.eql(['Hard disks'])
    await desktop.read('isDisabled').should.be.true()
    // a disabled field set disables its controls
    await the(desktop.find(CheckboxHarness).isDisabled).should.be.true()

    const sync = new FieldHarness('sync')
    await sync.read('orientation').should.equal('horizontal')
    await sync.read('isDisabled').should.be.true()
    await sync.read('isInvalid').should.be.false()
    await sync
      .read('descriptions')
      .should.eql([
        'Your folders are being synced with iCloud Drive.',
        'You can access them from other devices.',
      ])
    await sync
      .read('description')
      .should.equal(
        'Your folders are being synced with iCloud Drive. You can access them from other devices.',
      )
    await sync.read('control').should.equal(FixtureHarness.byId('sync').element)
    await sync.read('error').should.equal('')
    const checkbox = sync.find(CheckboxHarness)
    await sync.locate('labelElement').click()
    // a press on its label toggles its checkbox
    await checkbox.read('isChecked').should.be.false()
    // has-[>[data-slot=field-content]]:items-start
    await the(flexAlignment(style(sync.element).alignItems)).should.equal('flex-start')
    // has-[>[data-slot=field-content]]:[&>[role=checkbox],[role=radio]]:mt-px
    await checkbox.styleOf('element', 'margin-top').should.equal('1px')

    const email = new FieldHarness('email')
    await email.read('isInvalid').should.be.true()
    await email.read('error').should.equal('Enter a valid email address.')
    await email.read('errors').should.eql(['Enter a valid email address.'])
    await email.read('content').should.be.null()
    await email.read('title').should.equal('')
    await email.find(InputHarness).fillIn('ada@example.com')
    await the(email.find(InputHarness).value).should.equal('ada@example.com')
    await email.read('text').should.equal('Email Enter a valid email address.')
    await a11yAudit()
  })

  test('RTL: a horizontal field starts at the right, and an error list indents from it', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="width: 300px">
            <Field @name="rtl" @orientation="horizontal">
              <Switch @name="rtl" id="rtl" />
              <FieldLabel for="rtl">المصادقة متعددة العوامل</FieldLabel>
            </Field>
            <Field @name="errors">
              <FieldError @errors={{array (hash message="قصير جدا") (hash message="يحتاج رقما")}} />
            </Field>
          </div>
        </DirectionProvider>
      </template>,
    )
    const field = new FieldHarness('rtl')
    const row = field.element.getBoundingClientRect()
    const control = new SwitchHarness('rtl').element.getBoundingClientRect()
    // the switch is on the right
    await the(Math.round(control.right)).should.equal(Math.round(row.right))
    const label = field.labelElement!.getBoundingClientRect()
    // its label is to the left of it
    await the(label.right).should.not.be.above(control.left)
    const list = style(new ErrorListFieldHarness('errors').errorList!)
    // ms-4 is on the right
    await the(list.marginRight).should.equal('16px')
    await the(list.marginLeft).should.equal('0px')
    await a11yAudit()
  })

  test('@as and each part modifier render the same classes and attributes', async function () {
    await render(
      <template>
        <div>
          <Field @name="f" @orientation="horizontal" @invalid={{true}} data-case="field">x</Field>
          <div
            {{asField name="f" orientation="horizontal" invalid=true}}
            data-case="field-m"
          >x</div>
          <FieldSet @name="s" data-case="set">x</FieldSet>
          <fieldset {{asFieldSet name="s"}} data-case="set-m">x</fieldset>
          <fieldset>
            <FieldLegend @variant="label" data-case="legend">x</FieldLegend>
          </fieldset>
          <fieldset>
            <legend {{asFieldLegend variant="label"}} data-case="legend-m">x</legend>
          </fieldset>
          <FieldGroup @name="g" data-case="group">x</FieldGroup>
          <div {{asFieldGroup name="g"}} data-case="group-m">x</div>
          <FieldContent data-case="content">x</FieldContent>
          <div {{asFieldContent}} data-case="content-m">x</div>
          <FieldTitle data-case="title">x</FieldTitle>
          <div {{asFieldTitle}} data-case="title-m">x</div>
          <FieldDescription data-case="description">x</FieldDescription>
          <p {{asFieldDescription}} data-case="description-m">x</p>
          <FieldLabel @name="l" for="i" data-case="label">x</FieldLabel>
          <label {{asFieldLabel name="l"}} for="i" data-case="label-m">x</label>
          <input id="i" aria-label="x" />
          <Field @as="section" @name="section">x</Field>
          <FieldDescription @as="div" data-case="as-description">x</FieldDescription>
        </div>
      </template>,
    )
    for (const name of [
      'field',
      'set',
      'legend',
      'group',
      'content',
      'title',
      'description',
      'label',
    ]) {
      // the part and its modifier render the same
      await the(rendering(FixtureHarness.byCase(name).element)).should.eql(
        rendering(FixtureHarness.byCase(`${name}-m`).element),
      )
    }
    await the(rendering(FixtureHarness.byCase('field').element).classes).should.eql(
      fieldClasses({ orientation: 'horizontal' }).split(' ').sort(),
    )
    for (const [attribute, value] of Object.entries(
      fieldAttributes({ orientation: 'horizontal', invalid: true, name: 'f' }),
    )) {
      await FixtureHarness.byCase('field')
        .attributeOf('element', attribute)
        .should.equal(value ?? null)
    }
    await the(rendering(FixtureHarness.byCase('label').element).classes).should.eql(
      fieldLabelClasses().split(' ').sort(),
    )
    await new FieldHarness('section').tagNameOf('element').should.equal('section')
    await new FieldHarness('section').classesOf('element').should.include('jn-field')
    await FixtureHarness.byCase('as-description').tagNameOf().should.equal('div')
    await FixtureHarness.byCase('as-description').classesOf().should.include('jn-field-description')
    await a11yAudit()
  })

  test('a caller’s data-invalid and data-disabled work as upstream’s examples write them', async function () {
    await render(
      <template>
        <Field @name="email" data-invalid="true" data-disabled="true">
          <FieldLabel for="email">Email</FieldLabel>
          <Input id="email" disabled />
        </Field>
      </template>,
    )
    const field = new FieldHarness('email')
    await field.read('isInvalid').should.be.true()
    await field.read('isDisabled').should.be.true()
    await field.styleOf('element', 'color').should.equal(resolved('var(--destructive)'))
    await a11yAudit()
  })
})
