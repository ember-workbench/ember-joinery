import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { htmlSafe } from '@ember/template'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Command } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Button, Icon, Kbd, KbdGroup } from '@ember-joinery/ember'
import {
  ButtonHarness,
  IconHarness,
  KbdGroupHarness,
  KbdHarness,
  the,
} from '@ember-joinery/test-support'
import mauve from '@ember-joinery/ember/themes/mauve.css?raw'
import mist from '@ember-joinery/ember/themes/mist.css?raw'
import neutral from '@ember-joinery/ember/themes/neutral.css?raw'
import olive from '@ember-joinery/ember/themes/olive.css?raw'
import stone from '@ember-joinery/ember/themes/stone.css?raw'
import taupe from '@ember-joinery/ember/themes/taupe.css?raw'
import zinc from '@ember-joinery/ember/themes/zinc.css?raw'

const THEMES = { mauve, mist, neutral, olive, stone, taupe, zinc }

/** A theme's tokens, light (`:root`) or dark (`.dark`), as declarations for a `style`. */
function tokens(css: string, block: ':root' | '.dark'): string {
  const start = css.indexOf(`${block} {`)
  return css.slice(css.indexOf('{', start) + 1, css.indexOf('}', start))
}

/** A rendered length in pixels. */
const px = (value: string) => Number.parseFloat(value)

/** What a CSS colour (`var(--muted)`) computes to here, to compare with a rendered one. */
function color(value: string, property: 'color' | 'backgroundColor' = 'backgroundColor'): string {
  const probe = document.createElement('div')
  probe.style[property] = value
  getRootElement().append(probe)
  const computed = getComputedStyle(probe)[property]
  probe.remove()
  return computed
}

module('Integration | components | kbd', function (hooks) {
  setupRenderingTest(hooks)

  test('Kbd and KbdGroup render kbd elements with upstream classes and data attributes', async function () {
    await render(
      <template>
        <KbdGroup @name="bold">
          <Kbd @name="ctrl">Ctrl</Kbd>
          <span>+</span>
          <Kbd>B</Kbd>
        </KbdGroup>
      </template>,
    )
    const ctrl = new KbdHarness('ctrl')
    await ctrl.tagNameOf().should.equal('kbd')
    await ctrl.classesOf().should.include('jn-kbd')
    await ctrl.attributeOf('element', 'data-slot').should.equal('kbd')
    await ctrl.attributeOf('element', 'data-test-jn').should.equal('kbd')
    await ctrl.read('label').should.equal('Ctrl')

    const bold = new KbdGroupHarness('bold')
    // a <kbd> of <kbd>s: one input of several keys
    await bold.tagNameOf().should.equal('kbd')
    await bold.classesOf().should.include('jn-kbd-group')
    await bold.attributeOf('element', 'data-slot').should.equal('kbd-group')
    await bold.attributeOf('element', 'data-test-jn').should.equal('kbd-group')
    await bold.read('keys').should.eql(['Ctrl', 'B'])
    await bold.read('label').should.equal('Ctrl + B')
    await bold.read('kbds').should.have.length(2)
    await a11yAudit()
  })

  test('its style sheet sizes and colours it, without Tailwind', async function () {
    await render(
      <template>
        <Kbd @name="key">K</Kbd>
        <KbdGroup @name="group">
          <Kbd @name="word">Ctrl</Kbd>
          <Kbd @name="icon"><Icon @icon={{Command}} /></Kbd>
        </KbdGroup>
      </template>,
    )
    const key = new KbdHarness('key')
    await key.styleOf('element', 'display').should.equal('inline-flex')
    // h-5
    await key.styleOf('element', 'height').should.equal('20px')
    // min-w-5
    await key.styleOf('element', 'min-width').should.equal('20px')
    // w-fit, no narrower than min-w-5
    await key.styleOf('element', 'width').should.equal('20px')
    // px-1
    await the(px(await key.styleOf('element', 'padding-left'))).should.equal(4)
    // text-xs
    await key.styleOf('element', 'font-size').should.equal('12px')
    // font-medium
    await key.styleOf('element', 'font-weight').should.equal('500')
    // font-sans
    await key.styleOf('element', 'font-family').should.match(/ui-sans-serif|system-ui|sans-serif/)
    await key.styleOf('element', 'font-style').should.equal('normal')
    // rounded-sm: the theme's --radius × 0.6
    await key.styleOf('element', 'border-top-left-radius').should.equal('6px')
    // bg-muted
    await key.styleOf('element', 'background-color').should.equal(color('var(--muted)'))
    // upstream's text-muted-foreground, with a fifth of --foreground for AA
    await key
      .styleOf('element', 'color')
      .should.equal(
        color('color-mix(in oklab, var(--muted-foreground), var(--foreground) 20%)', 'color'),
      )
    await key.styleOf('element', 'pointer-events').should.equal('none')
    await key.styleOf('element', 'user-select').should.equal('none')
    // w-fit grows
    await the(px(await new KbdHarness('word').styleOf('element', 'width'))).should.be.above(20)

    // an svg without a size- class is size-3
    await new KbdHarness('icon').find(IconHarness).styleOf('element', 'width').should.equal('12px')

    const group = new KbdGroupHarness('group')
    await group.styleOf('element', 'display').should.equal('inline-flex')
    await group.styleOf('element', 'align-items').should.equal('center')
    // gap-1
    await group.styleOf('element', 'column-gap').should.equal('4px')
    await a11yAudit()
  })

  test('its keys meet WCAG AA, 4.5:1, in every base colour, light and dark', async function () {
    const themes = Object.entries(THEMES).flatMap(([name, css]) =>
      (['light', 'dark'] as const).map(mode => ({
        name: `${name}-${mode}`,
        style: htmlSafe(
          `${tokens(css, mode === 'light' ? ':root' : '.dark')}; background: var(--background); padding: 4px`,
        ),
      })),
    )
    await render(
      <template>
        {{#each themes as |theme|}}
          <div style={{theme.style}}><Kbd @name={{theme.name}}>Ctrl</Kbd></div>
        {{/each}}
      </template>,
    )
    await the(themes.length).should.equal(14)
    // axe finds no colour-contrast violation
    await a11yAudit({ include: [['#ember-testing-container']] }, { runOnly: ['color-contrast'] })
  })

  test('it takes attributes, and @as renders another tag', async function () {
    await render(
      <template>
        <Kbd @name="mine" class="mine" title="Escape">Esc</Kbd>
        <Kbd @name="span" @as="span">Tab</Kbd>
        <KbdGroup @name="group" @as="span"><Kbd>A</Kbd></KbdGroup>
      </template>,
    )
    const mine = new KbdHarness('mine')
    await mine.classesOf().should.include('mine')
    await mine.classesOf().should.include('jn-kbd')
    await mine.attributeOf('element', 'title').should.equal('Escape')
    const asSpan = new KbdHarness('span')
    await asSpan.tagNameOf().should.equal('span')
    await asSpan.classesOf().should.include('jn-kbd')
    const group = new KbdGroupHarness('group')
    await group.tagNameOf().should.equal('span')
    await group.classesOf().should.include('jn-kbd-group')
    await a11yAudit()
  })

  test('keyboard: keys are shown, not used, so they take no focus or presses', async function () {
    await render(
      <template>
        <Kbd @name="key">K</Kbd>
      </template>,
    )
    const key = new KbdHarness('key')
    // not in the tab order
    await the(key.element.tabIndex).should.equal(-1)
    // a press goes to what is under it
    await key.styleOf('element', 'pointer-events').should.equal('none')
    await a11yAudit()
  })

  test('in a Button, it takes an icon’s side, and right to left the inline end is the left', async function () {
    await render(
      <template>
        <Button @name="ltr" @variant="outline">Accept
          <Kbd data-icon="inline-end">⏎</Kbd></Button>
        <DirectionProvider @dir="rtl">
          <Button @name="rtl" @variant="outline">قبول
            <Kbd data-icon="inline-end">⏎</Kbd></Button>
          <KbdGroup @name="rtl-group"><Kbd>Ctrl</Kbd><Kbd>B</Kbd></KbdGroup>
        </DirectionProvider>
      </template>,
    )
    for (const [name, onTheRight] of [
      ['ltr', true],
      ['rtl', false],
    ] as const) {
      const button = new ButtonHarness(name)
      const box = await button.boxOf()
      const kbd = await button.find(KbdHarness).boxOf()
      // the key's side, for each direction
      await the(kbd.left > box.left + box.width / 2).should.equal(onTheRight)
    }
    // has-data-[icon=inline-end]:pe-2 puts the narrower padding beside the key.
    await the(px(await new ButtonHarness('ltr').styleOf('element', 'padding-right'))).should.equal(
      8,
    )
    await the(px(await new ButtonHarness('rtl').styleOf('element', 'padding-left'))).should.equal(8)

    const [ctrl, b] = new KbdGroupHarness('rtl-group').kbds
    // right to left, the first key is on the right
    await the((await ctrl!.boxOf()).left).should.be.above((await b!.boxOf()).left)
    await a11yAudit()
  })
})
