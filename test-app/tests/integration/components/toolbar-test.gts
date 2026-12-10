import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Button, Toolbar } from '@ember-joinery/ember'
import { ToolbarHarness, tab, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

const box = (element: Element) => element.getBoundingClientRect()

module('Integration | components | toolbar', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a toolbar with its groups, a separator and its controls', async function () {
    await render(
      <template>
        <Toolbar @name="format" aria-label="Text formatting" as |t|>
          <t.Group aria-label="Style">
            <Button @variant="ghost" {{t.item}}>Bold</Button>
            <Button @variant="ghost" {{t.item}}>Italic</Button>
          </t.Group>
          <t.Separator />
          <t.Spacer />
          <Button {{t.item}}>Share</Button>
        </Toolbar>
      </template>,
    )
    const toolbar = new ToolbarHarness('format')
    await toolbar.tagNameOf('element').should.equal('div')
    await toolbar.classesOf('element').should.include('jn-toolbar')
    await toolbar.attributeOf('element', 'role').should.equal('toolbar')
    await toolbar.attributeOf('element', 'aria-orientation').should.equal('horizontal')
    await toolbar.attributeOf('element', 'data-slot').should.equal('toolbar')
    await toolbar.attributeOf('element', 'data-size').should.equal('default')
    await toolbar.read('label').should.equal('Text formatting')
    await toolbar.read('orientation').should.equal('horizontal')
    await toolbar.read('size').should.equal('default')
    await toolbar.read('labels').should.eql(['Bold', 'Italic', 'Share'])
    await the(toolbar.groups.length).should.equal(1)
    await toolbar.classesOf(toolbar.groups[0] ?? null).should.include('jn-toolbar-group')
    await toolbar.attributeOf(toolbar.groups[0] ?? null, 'role').should.equal('group')
    await toolbar.attributeOf(toolbar.groups[0] ?? null, 'aria-label').should.equal('Style')
    await the(toolbar.separators.length).should.equal(1)
    await toolbar.classesOf(toolbar.separators[0] ?? null).should.include('jn-toolbar-separator')
    await toolbar.attributeOf(toolbar.separators[0] ?? null, 'role').should.equal('separator')
    // the line in a row is vertical
    await toolbar
      .attributeOf(toolbar.separators[0] ?? null, 'aria-orientation')
      .should.equal('vertical')
    // the style sheet lays it out
    await the(getComputedStyle(toolbar.element).display).should.equal('flex')
    await the(getComputedStyle(toolbar.element).minHeight).should.equal('40px')
    const [, , share] = toolbar.controls
    // the spacer pushes what follows to the end
    await the(box(toolbar.element).right - box(share!).right < 2).should.be.true()
    await a11yAudit()
  })

  test('its controls share one tab stop, and the arrow keys move between them', async function () {
    await render(
      <template>
        <button type="button">Before</button>
        <Toolbar aria-label="Actions" as |t|>
          <Button {{t.item}}>One</Button>
          <Button {{t.item}}>Two</Button>
          <Button disabled {{t.item focusable=false}}>Off</Button>
          <Button {{t.item}}>Three</Button>
        </Toolbar>
        <button type="button" data-test-after>After</button>
      </template>,
    )
    const toolbar = new ToolbarHarness()
    await toolbar.focus()
    // Tab enters on the first control
    await toolbar.read('focusedLabel').should.equal('One')
    await toolbar.press('ArrowRight')
    await toolbar.read('focusedLabel').should.equal('Two')
    await toolbar.press('ArrowRight')
    // it skips a control that cannot take focus
    await toolbar.read('focusedLabel').should.equal('Three')
    await toolbar.press('ArrowRight')
    // and wraps round
    await toolbar.read('focusedLabel').should.equal('One')
    await toolbar.press('ArrowLeft')
    await toolbar.read('focusedLabel').should.equal('Three')
    await toolbar.press('Home')
    await toolbar.read('focusedLabel').should.equal('One')
    await toolbar.press('End')
    await toolbar.read('focusedLabel').should.equal('Three')
    await toolbar.press('ArrowDown')
    // the other axis does nothing
    await toolbar.read('focusedLabel').should.equal('Three')
    // the control with focus is the tab stop
    await toolbar.read('tabStop').should.equal(toolbar.focused)
    await tab()
    const after = new FixtureHarness('after')
    // Tab leaves the toolbar in one step
    await after.isFocusedAt().should.be.true()
    await after.textOf().should.equal('After')
    await tab({ shift: true })
    // and comes back to the control it left
    await toolbar.read('focusedLabel').should.equal('Three')
    await a11yAudit()
  })

  test('@loop={{false}} stops at the ends', async function () {
    await render(
      <template>
        <Toolbar @loop={{false}} aria-label="Actions" as |t|>
          <Button {{t.item}}>One</Button>
          <Button {{t.item}}>Two</Button>
        </Toolbar>
      </template>,
    )
    const toolbar = new ToolbarHarness()
    await toolbar.focus()
    await toolbar.press('ArrowLeft')
    await toolbar.read('focusedLabel').should.equal('One')
    await toolbar.press('End')
    await toolbar.press('ArrowRight')
    await toolbar.read('focusedLabel').should.equal('Two')
  })

  test('a vertical toolbar is a column, and the up and down arrows move', async function () {
    await render(
      <template>
        <Toolbar @orientation="vertical" @size="sm" aria-label="Tools" as |t|>
          <Button {{t.item}}>Select</Button>
          <t.Separator />
          <Button {{t.item}}>Draw</Button>
        </Toolbar>
      </template>,
    )
    const toolbar = new ToolbarHarness()
    await toolbar.read('orientation').should.equal('vertical')
    await toolbar.read('size').should.equal('sm')
    // horizontal is the default of a separator
    await toolbar.attributeOf(toolbar.separators[0] ?? null, 'aria-orientation').should.be.null()
    const [select, draw] = toolbar.controls
    // the controls stack
    await the(box(draw!).top >= box(select!).bottom).should.be.true()
    await toolbar.focus()
    await toolbar.press('ArrowRight')
    // left and right do nothing
    await toolbar.read('focusedLabel').should.equal('Select')
    await toolbar.press('ArrowDown')
    await toolbar.read('focusedLabel').should.equal('Draw')
    await toolbar.press('ArrowUp')
    await toolbar.read('focusedLabel').should.equal('Select')
    await a11yAudit()
  })

  test('the thirds keep the centre centred', async function () {
    await render(
      <template>
        <Toolbar @size="lg" aria-label="Window" style="width: 600px" as |t|>
          <t.Leading><Button {{t.item}}>Back</Button></t.Leading>
          <t.Center><Button {{t.item}}>Day</Button><Button {{t.item}}>Week</Button></t.Center>
          <t.Trailing><Button {{t.item}}>Search for something long</Button></t.Trailing>
        </Toolbar>
        <Toolbar @name="own" aria-label="Own" as |t|>
          <header {{t.leading}}>Start</header>
          <div {{t.center}}>Middle</div>
          <footer {{t.trailing}}>End</footer>
        </Toolbar>
      </template>,
    )
    const toolbar = new ToolbarHarness({ index: 0 })
    const middle = (element: Element) => (box(element).left + box(element).right) / 2
    // the centre third is in the middle, whatever the ends hold
    await the(
      Boolean(Math.abs(middle(toolbar.part('center')) - middle(toolbar.element)) < 2),
    ).should.be.true()
    // the trailing third ends at the end
    await the(
      Boolean(box(toolbar.element).right - box(toolbar.controls.at(-1)!).right < 2),
    ).should.be.true()
    const own = new ToolbarHarness('own')
    await own.tagNameOf(own.part('leading')).should.equal('header')
    await own.classesOf(own.part('leading')).should.include('jn-toolbar-leading')
    await own.classesOf(own.part('center')).should.include('jn-toolbar-center')
    await own.tagNameOf(own.part('trailing')).should.equal('footer')
    await own.classesOf(own.part('trailing')).should.include('jn-toolbar-trailing')
    await a11yAudit()
  })

  test('right to left, the left arrow moves forward', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <Toolbar aria-label="إجراءات" as |t|>
            <Button {{t.item}}>واحد</Button>
            <Button {{t.item}}>اثنان</Button>
          </Toolbar>
        </DirectionProvider>
      </template>,
    )
    const toolbar = new ToolbarHarness()
    const [one, two] = toolbar.controls
    // the first control is on the right
    await the(box(one!).left > box(two!).left).should.be.true()
    await toolbar.focus()
    await toolbar.press('ArrowLeft')
    await toolbar.read('focusedLabel').should.equal('اثنان')
    await toolbar.press('ArrowRight')
    await toolbar.read('focusedLabel').should.equal('واحد')
    await a11yAudit()
  })
})
