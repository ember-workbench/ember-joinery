import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Shadowed } from '@ember-joinery/primitives/shadowed'
import { Zoetrope } from '@ember-joinery/primitives/zoetrope'
import {
  findInFirstShadow,
  findInShadow,
  findShadow,
  hasShadowRoot,
  the,
} from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { Preview } from 'test-app/tests/helpers/harnesses/primitives/shadowed'

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

class Include {
  @tracked on = true
}

class Counter {
  @tracked count = 0
  increment = () => (this.count += 1)
}

module('Integration | primitives | shadowed', function (hooks) {
  setupRenderingTest(hooks)

  test('its content renders in a shadow root', async function () {
    await render(
      <template>
        <div data-test-page>
          out of shadow
          <Shadowed @name="preview" class="preview">
            <p class="note">in shadow</p>
          </Shadowed>
        </div>
      </template>,
    )
    const preview = new Preview('preview')
    await fixture('page').textOf('element').should.equal('out of shadow')
    // the light DOM doesn’t have it
    await fixture('page').textOf('element').should.not.include('in shadow')
    // the attributes go on the outer element
    await preview.classesOf('element').should.include('preview')
    await the(preview.shadowRoot.mode).should.equal('open')
    await preview.read('text').should.equal('in shadow')
    await preview.textOf('note').should.equal('in shadow')
    await preview.read('paragraphs').should.have.length(1)
    await a11yAudit()
  })

  test('the app’s styles don’t reach it', async function () {
    await render(
      <template>
        <style>
          p.skewed {
            transform: skew(5deg, 5deg);
          }
        </style>
        <p class="skewed" id="outside" data-test-outside>affected by the global styles</p>
        <Shadowed>
          <p class="skewed">not affected</p>
        </Shadowed>
      </template>,
    )
    const preview = new Preview()
    await fixture('outside').styleOf('element', 'transform').should.not.equal('none')
    await preview.styleOf('paragraph', 'transform').should.equal('none')
    await a11yAudit()
  })

  test('@includeStyles brings the page’s style sheets in', async function () {
    const style = document.createElement('style')
    style.textContent = '.from-head { color: rgb(255, 0, 0); }'
    document.head.append(style)
    try {
      await render(
        <template>
          <Shadowed @name="with" @includeStyles={{true}}>
            <p class="from-head">styled</p>
          </Shadowed>
          <Shadowed @name="without">
            <p class="from-head">unstyled</p>
          </Shadowed>
        </template>,
      )
      const withStyles = new Preview('with')
      const without = new Preview('without')
      await withStyles.styleOf('paragraph', 'color').should.equal('rgb(255, 0, 0)')
      await without.styleOf('paragraph', 'color').should.not.equal('rgb(255, 0, 0)')
      await the(withStyles.styleSheetCount > without.styleSheetCount).should.be.true()
      // the copies are in the content’s element
      await withStyles.locate('styleCopy').should.not.be.absent()
      // their CSS isn’t text
      await withStyles.read('text').should.equal('styled')
      await a11yAudit()
    } finally {
      style.remove()
    }
  })

  test('@includeStyles turned off takes the page’s sheets out again, and leaves its own', async function () {
    const sheet = new CSSStyleSheet()
    sheet.replaceSync('.adopted { color: rgb(0, 128, 0); }')
    document.adoptedStyleSheets = [...document.adoptedStyleSheets, sheet]
    const state = new Include()
    try {
      await render(
        <template>
          <Shadowed @includeStyles={{state.on}}>
            <p class="adopted">adopted</p>
            <Zoetrope aria-label="Cards">
              <:content><a href="/cards/1">Card</a></:content>
            </Zoetrope>
          </Shadowed>
        </template>,
      )
      const preview = new Preview()
      const color = () => preview.styleOf('paragraph', 'color')
      // the page’s adopted sheet applies
      await color().should.equal('rgb(0, 128, 0)')
      await the(preview.shadowRoot.adoptedStyleSheets.includes(sheet)).should.be.true()

      state.on = false
      await settled()
      // not any more
      await color().should.not.equal('rgb(0, 128, 0)')
      await the(preview.shadowRoot.adoptedStyleSheets.includes(sheet)).should.be.false()
      // nor the copies
      await preview.read('styleCopy').should.be.null()
      // the Zoetrope’s own rules stay
      await preview.styleOf('zoetropeTrack', 'display').should.equal('flex')

      state.on = true
      await settled()
      // and back
      await color().should.equal('rgb(0, 128, 0)')
      await a11yAudit()
    } finally {
      document.adoptedStyleSheets = document.adoptedStyleSheets.filter(other => other !== sheet)
    }
  })

  test('the content is still the component’s: its state and actions', async function () {
    const counter = new Counter()
    await render(
      <template>
        <Shadowed>
          <button type="button" {{on "click" counter.increment}}>Clicked {{counter.count}}</button>
        </Shadowed>
      </template>,
    )
    const preview = new Preview()
    await preview.locate('button').click()
    await preview.read('text').should.equal('Clicked 1')
    counter.count = 5
    await settled()
    await preview.read('text').should.equal('Clicked 5')
    await a11yAudit()
  })

  test('a layout primitive inside it gets its rules there', async function () {
    await render(
      <template>
        <Shadowed>
          <Zoetrope aria-label="Cards">
            <:content><a href="/cards/1">Card</a></:content>
          </Zoetrope>
        </Shadowed>
      </template>,
    )
    const preview = new Preview()
    // adopted by the shadow root
    await preview.styleOf('zoetropeTrack', 'display').should.equal('flex')
    await a11yAudit()
  })

  test('the shadow DOM helpers', async function () {
    await render(
      <template>
        <div id="plain" data-test-plain></div>
        <Shadowed id="first"><h2>First</h2></Shadowed>
        <Shadowed id="second"><h2>Second</h2></Shadowed>
      </template>,
    )
    const host = findShadow()!
    const first = new Preview()
    await the(hasShadowRoot(host)).should.be.true()
    await the(hasShadowRoot(fixture('plain').element)).should.be.false()
    await first.textOf(findInFirstShadow('h2')).should.equal('First')
    await first.textOf(findInShadow(findShadow('#second')!, 'h2')).should.equal('Second')
    // no shadow root: nothing
    await the(findInShadow('#plain', 'h2')).should.be.null()
    await a11yAudit()
  })
})
