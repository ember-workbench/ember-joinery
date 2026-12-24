import { module, test } from 'qunit'
import { flexAlignment, setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { CircleX } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Button, Dialog, Input } from '@ember-joinery/ember'
import { ButtonHarness, DialogHarness, IconHarness, tab, the } from '@ember-joinery/test-support'
import {
  DialogParts,
  CircleIcon,
  EditProfile,
} from 'test-app/tests/helpers/harnesses/components/dialog'

/** Ends the content's entrance animation, so it is measured where it rests. */
function settle(element: Element | null): void {
  for (const animation of element?.getAnimations() ?? []) animation.finish()
}

module('Integration | components | dialog', function (hooks) {
  setupRenderingTest(hooks)

  test("it renders upstream's parts, with their classes and data attributes", async function () {
    await render(
      <template>
        <Dialog @name="edit-profile" as |d|>
          <Button @variant="outline" {{d.trigger}}>Edit profile</Button>
          <d.Content>
            <d.Header>
              <d.Title>Edit profile</d.Title>
              <d.Description>Make changes to your profile here.</d.Description>
            </d.Header>
            <d.Footer>
              <Button @variant="outline" @name="cancel" {{d.close}}>Cancel</Button>
              <Button @name="save">Save changes</Button>
            </d.Footer>
          </d.Content>
        </Dialog>
      </template>,
    )
    const dialog = new EditProfile()
    await dialog.attributeOf('element', 'data-test-jn').should.equal('dialog')
    await dialog.classesOf('trigger').should.include('jn-button')
    await dialog.classesOf('trigger').should.include('jn-button-variant-outline')
    // the trigger's data-slot, as upstream's asChild
    await dialog.attributeOf('trigger', 'data-slot').should.equal('dialog-trigger')
    await dialog.attributeOf('trigger', 'type').should.equal('button')
    await dialog.open()

    await dialog.classesOf('overlay').should.include('jn-dialog-overlay')
    await dialog.attributeOf('overlay', 'data-slot').should.equal('dialog-overlay')
    await dialog.classesOf('content').should.include('jn-dialog-content')
    await dialog.attributeOf('content', 'data-slot').should.equal('dialog-content')
    await dialog.attributeOf('content', 'data-state').should.equal('open')
    await dialog.classesOf('header').should.include('jn-dialog-header')
    await dialog.classesOf('footer').should.include('jn-dialog-footer')
    await dialog.tagNameOf('title').should.equal('h2')
    await dialog.classesOf('title').should.include('jn-dialog-title')
    await dialog.classesOf('title').should.include('jn-font-heading')
    await dialog.attributeOf('title', 'data-slot').should.equal('dialog-title')
    await dialog.classesOf('description').should.include('jn-dialog-description')
    await dialog.classesOf('closeButton').should.include('jn-dialog-close')
    await dialog.classesOf('closeButton').should.include('jn-button-variant-ghost')
    await dialog.classesOf('closeButton').should.include('jn-button-size-icon-sm')
    await dialog.attributeOf('closeButton', 'data-slot').should.equal('dialog-close')
    await dialog.attributeOf('closeButton', 'type').should.equal('button')
    await dialog
      .attributeOf(dialog.find(ButtonHarness, 'cancel').element, 'data-slot')
      .should.equal('dialog-close')
    await dialog.read('label').should.equal('Edit profile')
    // a child harness finds it in the top layer
    await the(dialog.save.label).should.equal('Save changes')
    await a11yAudit()
  })

  test("the site's example: a Save that saves and closes, driven by a page object", async function () {
    class Profile {
      @tracked name = ''
      setName = (value: string) => (this.name = value)
    }
    const profile = new Profile()
    let saved = 0
    const save = () => saved++
    await render(
      <template>
        <Dialog @name="edit-profile" as |d|>
          <Button @variant="outline" {{d.trigger}}>Edit profile</Button>
          <d.Content>
            <d.Header>
              <d.Title>Edit profile</d.Title>
              <d.Description>Make changes to your profile here.</d.Description>
            </d.Header>
            {{! The site's snippet leaves the input's label out, for brevity; the audit asks for one. }}
            <Input
              @name="name"
              @value={{profile.name}}
              @onValueChange={{profile.setName}}
              aria-label="Name"
            />
            <d.Footer>
              <Button @variant="outline" {{d.close}}>Cancel</Button>
              <Button @name="save" {{d.close}} {{on "click" save}}>Save changes</Button>
            </d.Footer>
          </d.Content>
        </Dialog>
      </template>,
    )
    const dialog = new EditProfile()
    await dialog.open()
    await dialog.name.fillIn('Ada')
    // the input's value goes to @onValueChange
    await the(profile.name).should.equal('Ada')
    await dialog.save.click()
    await dialog.read('isOpen').should.be.false()
    await the(saved).should.equal(1)
    await dialog.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })

  test('its style sheet centres it over the page, without Tailwind', async function () {
    await render(
      <template>
        <Dialog as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Content>
            <d.Header>
              <d.Title>Title</d.Title>
              <d.Description>Description</d.Description>
            </d.Header>
            <d.Footer>
              <Button>Save</Button>
            </d.Footer>
          </d.Content>
        </Dialog>
      </template>,
    )
    const dialog = new DialogParts()
    await dialog.open()
    const content = dialog.content!
    settle(content)
    const rect = content.getBoundingClientRect()

    await dialog.styleOf('content', 'position').should.equal('fixed')
    await dialog.styleOf('content', 'display').should.equal('grid')
    // sm:max-w-sm
    await dialog.styleOf('content', 'max-width').should.equal('384px')
    // w-full, up to its maximum
    await the(rect.width).should.equal(384)
    // p-4
    await dialog.styleOf('content', 'padding-top').should.equal('16px')
    // rounded-xl: the theme's --radius × 1.4
    await dialog.styleOf('content', 'border-top-left-radius').should.equal('14px')
    // bg-popover
    await dialog.styleOf('content', 'background-color').should.not.equal('rgba(0, 0, 0, 0)')
    // none of the browser's popover border
    await dialog.styleOf('content', 'border-top-width').should.equal('0px')
    // centred across the page
    await the(Math.abs(rect.left + rect.width / 2 - window.innerWidth / 2) <= 1).should.be.true()
    // and down it
    await the(Math.abs(rect.top + rect.height / 2 - window.innerHeight / 2) <= 1).should.be.true()

    await dialog.styleOf('overlay', 'position').should.equal('fixed')
    // inset-0
    await the(dialog.overlay!.getBoundingClientRect().width).should.equal(window.innerWidth)
    await the(dialog.overlay!.getBoundingClientRect().height).should.equal(window.innerHeight)
    // bg-black/10
    await dialog.styleOf('overlay', 'background-color').should.match(/^oklab\(0 .*\/ 0\.1\)$/)

    await dialog.styleOf('closeButton', 'position').should.equal('absolute')
    // top-2
    await dialog.styleOf('closeButton', 'top').should.equal('8px')
    // end-2
    await dialog.styleOf('closeButton', 'right').should.equal('8px')
    // icon-sm
    await dialog.styleOf('closeButton', 'width').should.equal('28px')

    await dialog.styleOf('footer', 'display').should.equal('flex')
    // sm:flex-row
    await dialog.styleOf('footer', 'flex-direction').should.equal('row')
    // sm:justify-end
    await the(flexAlignment(await dialog.styleOf('footer', 'justify-content'))).should.equal(
      'flex-end',
    )
    // it reaches the edges: -mx-4
    await dialog.styleOf('footer', 'margin-left').should.equal('-16px')
    await dialog.styleOf('footer', 'border-top-width').should.equal('1px')
    // text-base
    await dialog.styleOf('title', 'font-size').should.equal('16px')
    await dialog.styleOf('title', 'font-weight').should.equal('500')
    await dialog.styleOf('description', 'font-size').should.equal('14px')
    await a11yAudit()
  })

  test('it animates in and out with the data-state animations', async function () {
    await render(
      <template>
        <Dialog as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Content><d.Title>Title</d.Title></d.Content>
        </Dialog>
      </template>,
    )
    const dialog = new DialogHarness()
    await dialog.open()
    // animate-in
    await dialog.styleOf('content', 'animation-name').should.equal('enter')
    await dialog.styleOf('overlay', 'animation-name').should.equal('enter')
    await dialog.close()
    // gone once animate-out ended
    await dialog.read('content').should.be.null()
    await a11yAudit()
  })

  test('@showCloseButton, the close label and icon, and the footer close button', async function () {
    await render(
      <template>
        <Dialog @name="none" @defaultOpen={{true}} as |d|>
          <d.Content @showCloseButton={{false}}>
            <d.Title>No close button</d.Title>
            <d.Footer @showCloseButton={{true}} />
          </d.Content>
        </Dialog>
      </template>,
    )
    const none = new DialogHarness('none')
    // no close button in the corner
    await none.read('closeButton').should.be.null()
    const footerClose = none.find(ButtonHarness)
    // the footer's, upstream's showCloseButton
    await footerClose.read('label').should.equal('Close')
    await footerClose.read('variant').should.equal('outline')
    await footerClose.click()
    await none.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('the close button takes a label and an icon', async function () {
    await render(
      <template>
        <Dialog @defaultOpen={{true}} as |d|>
          <d.Content @closeLabel="Fermer" @closeIcon={{CircleX}}>
            <d.Title>Titre</d.Title>
          </d.Content>
        </Dialog>
      </template>,
    )
    const dialog = new DialogHarness()
    const close = new ButtonHarness({ within: dialog, index: 0 })
    // its hidden text names it
    await close.read('label').should.equal('Fermer')
    await close.find(IconHarness).classesOf('element').should.include('lucide')
    await the(close.find(IconHarness).isDecorative).should.be.true()
    // lucide's circle-x
    await close.find(CircleIcon).attributeOf('circle', 'r').should.equal('10')
    await dialog.close()
    await dialog.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('keyboard: focus moves in, Tab stays inside, Escape closes, and focus goes back', async function () {
    await render(
      <template>
        <Dialog as |d|>
          <Button @variant="outline" {{d.trigger}}>Open</Button>
          <d.Content>
            <d.Title>Title</d.Title>
            <d.Footer>
              <Button @name="cancel" @variant="outline" {{d.close}}>Cancel</Button>
              <Button @name="save">Save</Button>
            </d.Footer>
          </d.Content>
        </Dialog>
      </template>,
    )
    const dialog = new DialogHarness()
    await dialog.open()
    const cancel = dialog.find(ButtonHarness, 'cancel')
    const save = dialog.find(ButtonHarness, 'save')
    // focus moves to the first button
    await cancel.read('isFocused').should.be.true()

    await tab()
    await save.read('isFocused').should.be.true()
    await tab()
    // the close button comes last
    await dialog.isFocusedAt('closeButton').should.be.true()
    await tab()
    // and Tab goes round
    await cancel.read('isFocused').should.be.true()

    await dialog.pressEscape()
    await dialog.read('isOpen').should.be.false()
    await dialog.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })

  test('a press on the overlay, the close button, or a close part closes it', async function () {
    await render(
      <template>
        <Dialog as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Content>
            <d.Title>Title</d.Title>
            <d.Close>Done</d.Close>
          </d.Content>
        </Dialog>
      </template>,
    )
    const dialog = new DialogParts()
    await dialog.open()
    await dialog.pressOutside()
    // the overlay
    await dialog.read('isOpen').should.be.false()
    await dialog.isFocusedAt('trigger').should.be.true()

    await dialog.open()
    await dialog.locate('closeButton').click()
    // the close button
    await dialog.read('isOpen').should.be.false()

    await dialog.open()
    await dialog.locate('closePart').click()
    // its Close part
    await dialog.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('controlled with @open and @onOpenChange', async function () {
    class State {
      @tracked open = false
      set = (open: boolean) => (this.open = open)
    }
    const state = new State()
    await render(
      <template>
        <Dialog @open={{state.open}} @onOpenChange={{state.set}} as |d|>
          <d.Trigger>Open</d.Trigger>
          <d.Content><d.Title>Title</d.Title></d.Content>
        </Dialog>
      </template>,
    )
    const dialog = new DialogHarness()
    state.open = true
    await settled()
    await dialog.read('isOpen').should.be.true()
    await dialog.close()
    // the close button asked, and the caller closed it
    await the(state.open).should.be.false()
    await a11yAudit()
  })

  test('RTL: the close button moves to the start, and it stays centred', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <Dialog @defaultOpen={{true}} as |d|>
            <d.Content>
              <d.Title>تعديل الملف الشخصي</d.Title>
            </d.Content>
          </Dialog>
        </DirectionProvider>
      </template>,
    )
    const dialog = new DialogHarness()
    settle(dialog.content)
    // end-2 is on the left, right to left
    await dialog.styleOf('closeButton', 'left').should.equal('8px')
    const rect = dialog.content!.getBoundingClientRect()
    // start-1/2 with rtl:translate-x-1/2 keeps it centred
    await the(Math.abs(rect.left + rect.width / 2 - window.innerWidth / 2) <= 1).should.be.true()
    await dialog.styleOf('content', 'direction').should.equal('rtl')
    await a11yAudit()
  })
})
