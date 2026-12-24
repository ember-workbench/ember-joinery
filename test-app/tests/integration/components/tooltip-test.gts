import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Button, Tooltip, TooltipProvider } from '@ember-joinery/ember'
import { the } from '@ember-joinery/test-support'
import { ArrowTooltipHarness } from 'test-app/tests/helpers/harnesses/components/tooltip'

const rect = (element: Element) => element.getBoundingClientRect()

/** The colour a token resolves to, as computed styles report colours. */
function token(name: string): string {
  const probe = document.createElement('div')
  probe.style.setProperty('color', `var(${name})`)
  document.body.append(probe)
  const color = getComputedStyle(probe).color
  probe.remove()
  return color
}

function finishAnimations(element: Element) {
  for (const animation of element.getAnimations({ subtree: true })) animation.finish()
}

module('Integration | components | tooltip', function (hooks) {
  setupRenderingTest(hooks)

  test('it opens at once on hover, with upstream’s classes, slots and arrow', async function () {
    await render(
      <template>
        <Tooltip as |t|>
          <Button @variant="outline" {{t.trigger}}>Hover</Button>
          <t.Content><p>Add to library</p></t.Content>
        </Tooltip>
      </template>,
    )
    const tooltip = new ArrowTooltipHarness()
    await tooltip.attributeOf('trigger', 'data-slot').should.equal('button')
    await tooltip.attributeOf('trigger', 'data-state').should.equal('closed')

    const started = performance.now()
    await tooltip.hover()
    // no delay, as upstream’s provider
    await the(performance.now() - started < 300).should.be.true()
    await tooltip.read('isOpen').should.be.true()
    // its delay was 0
    await tooltip.read('state').should.equal('delayed-open')
    await tooltip.read('description').should.equal('Add to library')
    await tooltip.classesOf('content').should.include('jn-tooltip-content')
    await tooltip.attributeOf('content', 'data-slot').should.equal('tooltip-content')
    await tooltip.attributeOf('content', 'data-side').should.equal('top')
    await tooltip.attributeOf('content', 'role').should.equal('tooltip')
    await tooltip.classesOf('arrowSvg').should.include('jn-tooltip-arrow')
    await a11yAudit()

    await tooltip.unhover()
    await tooltip.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('its style sheet colours and places it, and its arrow, without Tailwind', async function () {
    await render(
      <template>
        <div style="position: fixed; top: 300px; left: 400px">
          <Tooltip @defaultOpen={{true}} as |t|>
            <t.Trigger>Hover</t.Trigger>
            <t.Content>Add to library</t.Content>
          </Tooltip>
        </div>
      </template>,
    )
    const tooltip = new ArrowTooltipHarness()
    const content = tooltip.content!
    finishAnimations(content)
    // bg-foreground
    await tooltip.styleOf('content', 'background-color').should.equal(token('--foreground'))
    // text-background
    await tooltip.styleOf('content', 'color').should.equal(token('--background'))
    // text-xs
    await tooltip.styleOf('content', 'font-size').should.equal('12px')
    // px-3
    await tooltip.styleOf('content', 'padding-left').should.equal('12px')
    await tooltip
      .styleOf('content', 'border-top-left-radius')
      .should.equal(await tooltip.styleOf('content', 'border-top-right-radius'))
    // so the arrow shows
    await tooltip.styleOf('content', 'overflow').should.equal('visible')

    // size-2.5
    await tooltip.styleOf('arrowSvg', 'width').should.equal('10px')
    // a square turned to a point
    await tooltip.styleOf('arrowSvg', 'rotate').should.equal('45deg')
    await tooltip.styleOf('arrowSvg', 'background-color').should.equal(token('--foreground'))

    const t = rect(tooltip.trigger)
    const c = rect(content)
    // above, the arrow’s height off
    await the(Math.abs(c.bottom - (t.top - 10)) <= 1).should.be.true()
    await a11yAudit()
  })

  test('keyboard: focus opens it, Escape and blur close it', async function () {
    await render(
      <template>
        <Tooltip as |t|>
          <Button {{t.trigger}}>Save</Button>
          <t.Content>Save Changes</t.Content>
        </Tooltip>
      </template>,
    )
    const tooltip = new ArrowTooltipHarness()
    await tooltip.focus()
    await tooltip.read('state').should.equal('instant-open')
    await tooltip.pressEscape()
    // Escape
    await tooltip.read('isOpen').should.be.false()
    await tooltip.blur()
    await tooltip.focus()
    await tooltip.read('isOpen').should.be.true()
    await tooltip.blur()
    // blur
    await tooltip.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('a provider sets a delay for the tooltips inside it', async function () {
    await render(
      <template>
        <TooltipProvider @delayDuration={{80}}>
          <Tooltip as |t|>
            <t.Trigger>Hover</t.Trigger>
            <t.Content>Delayed</t.Content>
          </Tooltip>
        </TooltipProvider>
      </template>,
    )
    const tooltip = new ArrowTooltipHarness()
    await tooltip.attributeOf('trigger', 'data-slot').should.equal('tooltip-trigger')
    const started = performance.now()
    await tooltip.hover()
    // the provider’s delay
    await the(performance.now() - started >= 75).should.be.true()
    await tooltip.read('isOpen').should.be.true()
    await a11yAudit()
  })

  test('each side, right to left too', async function () {
    await render(
      <template>
        <div style="position: fixed; top: 300px; left: 400px">
          <DirectionProvider @dir="rtl">
            <Tooltip @defaultOpen={{true}} as |t|>
              <t.Trigger>يسار</t.Trigger>
              <t.Content @side="left">إضافة إلى المكتبة</t.Content>
            </Tooltip>
          </DirectionProvider>
        </div>
      </template>,
    )
    const tooltip = new ArrowTooltipHarness()
    finishAnimations(tooltip.content!)
    // a physical side, as Radix’s
    await tooltip.read('side').should.equal('left')
    // on the left
    await the(rect(tooltip.content!).right <= rect(tooltip.trigger).left).should.be.true()
    await a11yAudit()
  })
})
