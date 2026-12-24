import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Hero } from '@ember-joinery/primitives/hero'
import { HeroHarness, the } from '@ember-joinery/test-support'
import { DetachedHero, PageHarness } from 'test-app/tests/helpers/harnesses/primitives/hero'

module('Integration | primitives | hero', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a positioned element the size of the viewport', async function () {
    await render(
      <template>
        <Hero @name="landing" class="landing">
          <h1>Joinery</h1>
        </Hero>
      </template>,
    )
    const hero = new HeroHarness('landing')
    await hero.tagNameOf('element').should.equal('div')
    await hero.classesOf('element').should.include('landing')
    await hero.textOf('element').should.equal('Joinery')
    await hero.attributeOf('element', 'data-jn-hero').should.not.be.null()

    // so what is inside can sit along its edges
    await hero.styleOf('element', 'position').should.equal('relative')
    // The test's container is scaled down, so compare its own CSS size with the viewport's.
    await the(hero.element.offsetWidth).should.equal(document.documentElement.clientWidth)
    await the(hero.element.offsetHeight).should.equal(window.innerHeight)
    await a11yAudit()
  })

  test('it uses the dynamic viewport units', async function () {
    await render(
      <template>
        <Hero>Content</Hero>
      </template>,
    )
    const rule = [...document.adoptedStyleSheets]
      .flatMap(sheet => [...sheet.cssRules])
      .map(rule => rule.cssText)
      .join('\n')
    // width and height
    await the(rule.includes('100dvw') && rule.includes('100dvh')).should.be.true()
    // in the joinery layer
    await the(rule.includes('@layer joinery')).should.be.true()
    await a11yAudit()
  })

  test('app CSS wins over its size', async function () {
    await render(
      <template>
        <style>
          .banner {
            width: 300px;
            height: 120px;
          }
        </style>
        <Hero class="banner">Content</Hero>
      </template>,
    )
    const hero = new HeroHarness()
    await the(hero.element.offsetWidth).should.equal(300)
    await the(hero.element.offsetHeight).should.equal(120)
    await hero.read('fillsViewport').should.be.false()
    await a11yAudit()
  })

  test('a layered class of yours wins too, once your CSS names the joinery layer first', async function () {
    // A page of its own, without joinery.css: an app on the primitives alone, with Tailwind's
    // layers, named as the guide's Primitives page says.
    const frame = document.createElement('iframe')
    frame.title = 'App'
    frame.style.cssText = 'width: 400px; height: 600px; border: 0'
    getRootElement().append(frame)
    const page = frame.contentDocument!
    const style = page.createElement('style')
    style.textContent = `
      @layer theme, base, joinery, components, utilities;
      @layer utilities { .h-80 { height: 20rem; } }
    `
    page.head.append(style)
    const body = page.body
    try {
      await render(
        <template>
          {{#in-element body}}
            <Hero @name="sized" class="h-80">Sized</Hero>
            <Hero @name="unsized">Unsized</Hero>
          {{/in-element}}
        </template>,
      )
      // A harness given the frame's body looks in the frame's document.
      const sized = new HeroHarness({ name: 'sized', within: body })
      const unsized = new HeroHarness({ name: 'unsized', within: body })
      // the rules are the frame’s
      await the(unsized.element.offsetHeight).should.equal(600)
      // the utility wins
      await the(sized.element.offsetHeight).should.equal(320)
    } finally {
      frame.remove()
    }
    await a11yAudit()
  })

  test('rendered into an element not in a document yet, it gets its rules once that is', async function () {
    // A shadow root of its own, so no earlier test has brought the rules in.
    const host = document.createElement('div')
    const shadow = host.attachShadow({ mode: 'open' })
    const detached = document.createElement('div')
    await render(
      <template>
        {{host}}
        {{#in-element detached}}<Hero>Content</Hero>{{/in-element}}
      </template>,
    )
    // Harnesses look in the document, which the element isn't in.
    const hero = new DetachedHero(detached)
    await the(shadow.adoptedStyleSheets.length).should.equal(0)

    shadow.append(detached)
    await new Promise(requestAnimationFrame)
    // adopted where it landed
    await the(shadow.adoptedStyleSheets.length).should.equal(1)
    await hero.styleOf('element', 'position').should.equal('relative')
    await a11yAudit()
  })

  test('the harness reads its size; it is a wrapper, so parts inside belong to the page', async function () {
    await render(
      <template>
        <div data-test-jn="page">
          <Hero>
            <p data-test-jn-part="headline">Big news</p>
          </Hero>
        </div>
      </template>,
    )
    const page = new PageHarness()
    const hero = page.find(HeroHarness)
    await page.textOf(page.part('headline')).should.equal('Big news')
    await hero.read('exists').should.be.true()
    const { width, height } = hero.size
    await the(width > 0 && height > 0).should.be.true()
    await a11yAudit()
  })
})
