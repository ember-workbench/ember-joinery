import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Button, Popover } from '@ember-joinery/ember'
import { ButtonHarness, PopoverHarness, tab, the } from '@ember-joinery/test-support'
import { Popover_ } from 'test-app/tests/helpers/harnesses/components/popover'

/** A rendered length in pixels. */
const px = (value: string) => Number.parseFloat(value)

/** The colour a token resolves to, as computed styles report colours. */
function token(name: string): string {
  const probe = document.createElement('div')
  probe.style.setProperty('color', `var(${name})`)
  document.body.append(probe)
  const color = getComputedStyle(probe).color
  probe.remove()
  return color
}

/** Ends the content's entry animation, so its computed style is the resting one. */
function finishAnimations(element: Element) {
  for (const animation of element.getAnimations()) animation.finish()
}

module('Integration | components | popover', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders upstream’s classes and slots, with a Button of your own as the trigger', async function () {
    await render(
      <template>
        <Popover @name="dimensions" as |p|>
          <Button @variant="outline" {{p.trigger}}>Open Popover</Button>
          <p.Content>
            <p.Header>
              <p.Title>Dimensions</p.Title>
              <p.Description>Set the dimensions for the layer.</p.Description>
            </p.Header>
          </p.Content>
        </Popover>
      </template>,
    )
    const popover = new Popover_('dimensions')
    const button = new ButtonHarness()
    // the Button is the trigger
    await popover.read('trigger').should.equal(button.element)
    // it keeps its own slot, as upstream’s asChild does
    await popover.attributeOf('trigger', 'data-slot').should.equal('button')
    await popover.attributeOf('trigger', 'aria-haspopup').should.equal('dialog')
    await popover.attributeOf('trigger', 'aria-expanded').should.equal('false')
    await popover.attributeOf('trigger', 'type').should.equal('button')

    await popover.open()
    await popover.classesOf('content').should.include('jn-popover-content')
    await popover.attributeOf('content', 'data-slot').should.equal('popover-content')
    await popover.attributeOf('content', 'data-state').should.equal('open')
    await popover.attributeOf('content', 'data-side').should.equal('bottom')
    await popover.attributeOf('content', 'data-align').should.equal('center')
    await popover.classesOf('header').should.include('jn-popover-header')
    await popover.classesOf('titleElement').should.include('jn-popover-title')
    await popover.tagNameOf('titleElement').should.equal('div')
    await popover.classesOf('descriptionElement').should.include('jn-popover-description')
    await popover.tagNameOf('descriptionElement').should.equal('p')
    // the Title names it
    await popover.read('label').should.equal('Dimensions')
    await popover.read('description').should.equal('Set the dimensions for the layer.')
    await a11yAudit()
  })

  test('its style sheet sizes, colours and places it, without Tailwind', async function () {
    await render(
      <template>
        <div style="position: fixed; top: 200px; left: 400px">
          <Popover @defaultOpen={{true}} as |p|>
            <p.Trigger>Open</p.Trigger>
            <p.Content>
              <p.Header>
                <p.Title>Dimensions</p.Title>
                <p.Description>Set the dimensions for the layer.</p.Description>
              </p.Header>
            </p.Content>
          </Popover>
        </div>
      </template>,
    )
    const popover = new Popover_()
    finishAnimations(popover.content!)
    // w-72
    await popover.styleOf('content', 'width').should.equal('288px')
    // p-2.5
    await popover.styleOf('content', 'padding-top').should.equal('10px')
    // rounded-lg
    await popover.styleOf('content', 'border-top-left-radius').should.equal('10px')
    await popover.styleOf('content', 'display').should.equal('flex')
    // not the browser’s popover overflow
    await popover.styleOf('content', 'overflow').should.equal('visible')
    // bg-popover
    await popover.styleOf('content', 'background-color').should.equal(token('--popover'))
    // text-popover-foreground
    await popover.styleOf('content', 'color').should.equal(token('--popover-foreground'))
    // shadow-md and its ring
    await popover.styleOf('content', 'box-shadow').should.not.equal('none')
    // text-sm
    await the(px(await popover.styleOf('content', 'font-size'))).should.equal(14)
    // from Radix’s custom property
    await the(Boolean(await popover.styleOf('content', 'transform-origin'))).should.be.true()
    // font-medium
    await popover.styleOf(popover.queryPart('title'), 'font-weight').should.equal('500')
    // the description is muted
    await popover.styleOf('descriptionElement', 'color').should.equal(token('--muted-foreground'))

    const t = await popover.boxOf('trigger')
    const c = await popover.boxOf('content')
    // 4px below its trigger
    await the(Math.abs(c.top - (t.bottom + 4))).should.not.be.above(1)
    // centred, as upstream’s default align
    await the(Math.abs(c.left + c.width / 2 - (t.left + t.width / 2))).should.not.be.above(1)
    await a11yAudit()
  })

  test('@align and @side, and right to left', async function () {
    await render(
      <template>
        <div style="position: fixed; top: 200px; left: 400px">
          <DirectionProvider @dir="rtl">
            <Popover @defaultOpen={{true}} as |p|>
              <p.Trigger>فتح</p.Trigger>
              <p.Content @align="start" dir="rtl">المحتوى</p.Content>
            </Popover>
          </DirectionProvider>
        </div>
      </template>,
    )
    const popover = new PopoverHarness()
    finishAnimations(popover.content!)
    const t = await popover.boxOf('trigger')
    const c = await popover.boxOf('content')
    // start is the right edge, right to left
    await the(Math.abs(c.right - t.right)).should.not.be.above(1)
    await popover.read('align').should.equal('start')
    await a11yAudit()
  })

  test('keyboard: focus moves in, Tab goes round inside, Escape closes it and focus returns', async function () {
    await render(
      <template>
        <Popover as |p|>
          <p.Trigger>Settings</p.Trigger>
          <p.Content aria-label="Settings">
            <button id="one" type="button">One</button>
            <button id="two" type="button">Two</button>
          </p.Content>
        </Popover>
      </template>,
    )
    const popover = new Popover_()
    await popover.open()
    await popover.isFocusedAt(popover.button('one')).should.be.true()
    await tab()
    await tab()
    // Tab goes round
    await popover.isFocusedAt(popover.button('one')).should.be.true()
    await popover.pressEscape()
    await popover.read('isOpen').should.be.false()
    await popover.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })

  test('the Trigger part renders upstream’s slot', async function () {
    await render(
      <template>
        <Popover as |p|>
          <p.Trigger>Open</p.Trigger>
          <p.Anchor>Anchor</p.Anchor>
          <p.Content>Content</p.Content>
        </Popover>
      </template>,
    )
    const popover = new Popover_()
    await popover.attributeOf('trigger', 'data-slot').should.equal('popover-trigger')
    await popover.tagNameOf('trigger').should.equal('button')
    await popover.locate('anchor').should.not.be.absent()
    await a11yAudit()
  })
})
