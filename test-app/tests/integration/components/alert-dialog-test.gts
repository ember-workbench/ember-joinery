import { module, test } from 'qunit'
import { flexAlignment, setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Bluetooth } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { AlertDialog, Button, Icon, type AlertDialogSize } from '@ember-joinery/ember'
import { ButtonHarness, pressOutside, tab, the } from '@ember-joinery/test-support'
import { Alert } from 'test-app/tests/helpers/harnesses/components/alert-dialog'

/** Ends the entrance animation, so it is measured where it rests. */
function settle(element: Element | null): void {
  for (const animation of element?.getAnimations() ?? []) animation.finish()
}

const SIZES: AlertDialogSize[] = ['default', 'sm']

module('Integration | components | alert-dialog', function (hooks) {
  setupRenderingTest(hooks)

  test("it renders upstream's parts, with Cancel and Action as Buttons", async function () {
    await render(
      <template>
        <AlertDialog @name="delete" as |a|>
          <Button @variant="outline" {{a.trigger}}>Show Dialog</Button>
          <a.Content>
            <a.Header>
              <a.Media><Icon @icon={{Bluetooth}} /></a.Media>
              <a.Title>Are you absolutely sure?</a.Title>
              <a.Description>This action cannot be undone.</a.Description>
            </a.Header>
            <a.Footer>
              <a.Cancel @name="cancel">Cancel</a.Cancel>
              <a.Action @name="continue">Continue</a.Action>
            </a.Footer>
          </a.Content>
        </AlertDialog>
      </template>,
    )
    const alert = new Alert('delete')
    await alert.attributeOf('element', 'data-test-jn').should.equal('alert-dialog')
    await alert.attributeOf('trigger', 'data-slot').should.equal('alert-dialog-trigger')
    await alert.open()

    await alert.read('role').should.equal('alertdialog')
    await alert.classesOf('content').should.include('jn-alert-dialog-content')
    await alert.classesOf('content').should.include('group/alert-dialog-content')
    await alert.attributeOf('content', 'data-size').should.equal('default')
    await alert.classesOf('overlay').should.include('jn-alert-dialog-overlay')
    await alert.classesOf('header').should.include('jn-alert-dialog-header')
    await alert.classesOf('footer').should.include('jn-alert-dialog-footer')
    await alert.classesOf('media').should.include('jn-alert-dialog-media')
    await alert.classesOf('title').should.include('jn-alert-dialog-title')
    await alert.classesOf('title').should.include('jn-font-heading')
    await alert.classesOf('description').should.include('jn-alert-dialog-description')

    const cancel = alert.find(ButtonHarness, 'cancel')
    const action = alert.find(ButtonHarness, 'continue')
    // Cancel is an outline button
    await cancel.read('variant').should.equal('outline')
    // Action is a default one
    await action.read('variant').should.equal('default')
    await action.classesOf('element').should.include('jn-alert-dialog-action')
    await action.attributeOf('element', 'data-slot').should.equal('alert-dialog-action')
    await cancel.classesOf('element').should.include('jn-alert-dialog-cancel')
    await cancel.attributeOf('element', 'data-slot').should.equal('alert-dialog-cancel')
    // no close button in the corner
    await alert.read('closeButton').should.be.null()
    await a11yAudit()
  })

  test('focus starts on Cancel, Tab stays inside, and Escape closes it', async function () {
    await render(
      <template>
        <AlertDialog as |a|>
          <a.Trigger>Delete</a.Trigger>
          <a.Content>
            <a.Header>
              <a.Title>Delete?</a.Title>
              <a.Description>This cannot be undone.</a.Description>
            </a.Header>
            <a.Footer>
              <a.Cancel>Cancel</a.Cancel>
              <a.Action>Delete</a.Action>
            </a.Footer>
          </a.Content>
        </AlertDialog>
      </template>,
    )
    const alert = new Alert()
    await alert.open()
    await alert.isFocusedAt('cancelButton').should.be.true()
    await tab()
    await alert.isFocusedAt('actionButton').should.be.true()
    await tab()
    // Tab goes round
    await alert.isFocusedAt('cancelButton').should.be.true()
    await alert.pressEscape()
    await alert.read('isOpen').should.be.false()
    await alert.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })

  test('a press outside keeps it; its buttons close it, and the action runs', async function () {
    let deleted = 0
    const remove = () => deleted++
    await render(
      <template>
        <AlertDialog as |a|>
          <a.Trigger>Delete</a.Trigger>
          <a.Content>
            <a.Header>
              <a.Title>Delete chat?</a.Title>
              <a.Description>This cannot be undone.</a.Description>
            </a.Header>
            <a.Footer>
              <a.Cancel>Cancel</a.Cancel>
              <a.Action @variant="destructive" {{on "click" remove}}>Delete</a.Action>
            </a.Footer>
          </a.Content>
        </AlertDialog>
      </template>,
    )
    const alert = new Alert()
    await alert.open()
    await alert.pressOutside()
    // a press on the overlay keeps it
    await alert.read('isOpen').should.be.true()
    await pressOutside()
    await alert.read('isOpen').should.be.true()
    await alert.classesOf('actionButton').should.include('jn-button-variant-destructive')

    await alert.cancel()
    await alert.read('isOpen').should.be.false()
    await the(deleted).should.equal(0)
    await alert.open()
    await alert.confirm()
    await alert.read('isOpen').should.be.false()
    await the(deleted).should.equal(1)
    await a11yAudit()
  })

  test('its style sheet sizes it, and @size="sm" narrows it and puts its buttons side by side', async function () {
    await render(
      <template>
        {{#each SIZES as |size|}}
          <AlertDialog @name={{size}} as |a|>
            <a.Trigger>{{size}}</a.Trigger>
            <a.Content @size={{size}}>
              <a.Header>
                <a.Media><Icon @icon={{Bluetooth}} /></a.Media>
                <a.Title>Allow accessory to connect?</a.Title>
                <a.Description>Do you want to allow the USB accessory?</a.Description>
              </a.Header>
              <a.Footer>
                <a.Cancel>Don't allow</a.Cancel>
                <a.Action>Allow</a.Action>
              </a.Footer>
            </a.Content>
          </AlertDialog>
        {{/each}}
      </template>,
    )
    const normal = new Alert('default')
    await normal.open()
    settle(normal.content)
    await normal.styleOf('content', 'position').should.equal('fixed')
    await normal.styleOf('content', 'display').should.equal('grid')
    // data-[size=default]:sm:max-w-sm
    await normal.styleOf('content', 'max-width').should.equal('384px')
    await normal.styleOf('content', 'padding-top').should.equal('16px')
    // at the start, from sm up
    await normal.styleOf('header', 'text-align').should.equal('start')
    // size-10
    await normal.styleOf('media', 'width').should.equal('40px')
    // its icon: size-6
    await normal.styleOf('mediaIcon', 'width').should.equal('24px')
    await normal.styleOf('footer', 'display').should.equal('flex')
    await normal.styleOf('footer', 'flex-direction').should.equal('row')
    await the(flexAlignment(await normal.styleOf('footer', 'justify-content'))).should.equal(
      'flex-end',
    )
    await normal.close()

    const small = new Alert('sm')
    await small.open()
    settle(small.content)
    await small.attributeOf('content', 'data-size').should.equal('sm')
    // data-[size=sm]:max-w-xs
    await small.styleOf('content', 'max-width').should.equal('320px')
    // centred
    await small.styleOf('header', 'text-align').should.equal('center')
    // group-data-[size=sm]:grid
    await small.styleOf('footer', 'display').should.equal('grid')
    // grid-cols-2: the buttons side by side
    await the(
      (await small.styleOf('footer', 'grid-template-columns')).split(' '),
    ).should.have.length(2)
    await a11yAudit()
  })

  test('RTL: the header starts on the right', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <AlertDialog @defaultOpen={{true}} as |a|>
            <a.Content>
              <a.Header>
                <a.Title>هل أنت متأكد تمامًا؟</a.Title>
                <a.Description>لا يمكن التراجع عن هذا الإجراء.</a.Description>
              </a.Header>
              <a.Footer>
                <a.Cancel>إلغاء</a.Cancel>
                <a.Action>متابعة</a.Action>
              </a.Footer>
            </a.Content>
          </AlertDialog>
        </DirectionProvider>
      </template>,
    )
    const alert = new Alert()
    settle(alert.content)
    const title = await alert.boxOf('title')
    const content = await alert.boxOf('content')
    // text-start: the title sits against the right padding
    await the(Math.abs(content.right - 16 - title.right) <= 1).should.be.true()
    const cancel = await alert.boxOf('cancelButton')
    const action = await alert.boxOf('actionButton')
    // the footer row runs right to left: Cancel first
    await the(cancel.left).should.be.above(action.left)
    await a11yAudit()
  })
})
