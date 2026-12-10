import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Button, HoverCard } from '@ember-joinery/ember'
import { ButtonHarness, HoverCardHarness, the } from '@ember-joinery/test-support'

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
  for (const animation of element.getAnimations()) animation.finish()
}

module('Integration | components | hover-card', function (hooks) {
  setupRenderingTest(hooks)

  test('it opens on hover after its delay, with upstream’s classes and slots', async function () {
    await render(
      <template>
        <HoverCard @openDelay={{10}} @closeDelay={{100}} as |h|>
          <Button @variant="link" {{h.trigger}}>Hover Here</Button>
          <h.Content class="flex w-64 flex-col gap-0.5">
            <div>@nextjs</div>
            <div>The React Framework – created and maintained by @vercel.</div>
          </h.Content>
        </HoverCard>
      </template>,
    )
    const card = new HoverCardHarness()
    // the Button is the trigger
    await card.read('trigger').should.equal(new ButtonHarness().element)
    await card.attributeOf('trigger', 'data-slot').should.equal('button')
    await card.attributeOf('trigger', 'data-state').should.equal('closed')

    await card.hover()
    await card.read('isOpen').should.be.true()
    await card.classesOf('content').should.include('jn-hover-card-content')
    await card.attributeOf('content', 'data-slot').should.equal('hover-card-content')
    await card.attributeOf('content', 'data-state').should.equal('open')
    await card.attributeOf('content', 'data-side').should.equal('bottom')
    await a11yAudit()

    await card.unhover()
    await card.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('its style sheet sizes, colours and places it, without Tailwind', async function () {
    await render(
      <template>
        <div style="position: fixed; top: 200px; left: 400px">
          <HoverCard @defaultOpen={{true}} as |h|>
            <h.Trigger href="#nextjs">@nextjs</h.Trigger>
            <h.Content>The React Framework</h.Content>
          </HoverCard>
        </div>
      </template>,
    )
    const card = new HoverCardHarness()
    finishAnimations(card.content!)
    // w-64
    await card.styleOf('content', 'width').should.equal('256px')
    // p-2.5
    await card.styleOf('content', 'padding-top').should.equal('10px')
    // bg-popover
    await card.styleOf('content', 'background-color').should.equal(token('--popover'))
    await card.styleOf('content', 'color').should.equal(token('--popover-foreground'))
    await card.styleOf('content', 'overflow').should.equal('visible')
    await card.tagNameOf('trigger').should.equal('a')
    await card.attributeOf('trigger', 'data-slot').should.equal('hover-card-trigger')

    const t = await card.boxOf('trigger')
    const c = await card.boxOf('content')
    // 4px below its trigger
    await the(Math.abs(c.top - (t.bottom + 4)) <= 1).should.be.true()
    await a11yAudit()
  })

  test('keyboard: focus opens it and blur closes it, after their delays', async function () {
    await render(
      <template>
        <HoverCard @openDelay={{10}} @closeDelay={{10}} as |h|>
          <h.Trigger href="#nextjs">@nextjs</h.Trigger>
          <h.Content>The React Framework</h.Content>
        </HoverCard>
      </template>,
    )
    const card = new HoverCardHarness()
    await card.focus()
    await card.read('isOpen').should.be.true()
    await card.pressEscape()
    // Escape
    await card.read('isOpen').should.be.false()
    await card.blur()
    await card.focus()
    await card.blur()
    // blur
    await card.read('isOpen').should.be.false()
    await a11yAudit()
  })

  test('each side, right to left too', async function () {
    await render(
      <template>
        <div style="position: fixed; top: 300px; left: 500px">
          <DirectionProvider @dir="rtl">
            <HoverCard @defaultOpen={{true}} as |h|>
              <h.Trigger href="#headphones">يمين</h.Trigger>
              <h.Content @side="right" dir="rtl">سماعات لاسلكية</h.Content>
            </HoverCard>
          </DirectionProvider>
        </div>
      </template>,
    )
    const card = new HoverCardHarness()
    finishAnimations(card.content!)
    await card.read('side').should.equal('right')
    const content = await card.boxOf('content')
    const trigger = await card.boxOf('trigger')
    // on the right
    await the(content.left >= trigger.right).should.be.true()
    await a11yAudit()
  })
})
