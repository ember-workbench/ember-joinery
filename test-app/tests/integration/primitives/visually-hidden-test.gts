import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { VisuallyHidden, visuallyHidden } from '@ember-joinery/primitives/visually-hidden'
import { the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { CloseButton } from 'test-app/tests/helpers/harnesses/primitives/visually-hidden'

/** Whether an element is hidden from sight: clipped to a 1px box taken out of the flow. */
function isVisuallyHidden(element: Element): boolean {
  const style = getComputedStyle(element)
  const box = element.getBoundingClientRect()
  return (
    style.position === 'absolute' &&
    style.overflow === 'hidden' &&
    style.clip === 'rect(0px, 0px, 0px, 0px)' &&
    box.width <= 1 &&
    box.height <= 1
  )
}

/** The test's own element with `data-test-<id>`. */
const fixture = (id: string) => new FixtureHarness(id)

module('Integration | primitives | visually-hidden', function (hooks) {
  setupRenderingTest(hooks)

  test('VisuallyHidden hides its content from sight, not from screen readers', async function () {
    await render(
      <template>
        <button type="button" id="close" data-test-close>
          <span aria-hidden="true">×</span>
          <VisuallyHidden class="label" data-test-label>Close</VisuallyHidden>
        </button>
      </template>,
    )
    const label = fixture('label')
    await label.attributeOf('element', 'data-slot').should.equal('visually-hidden')
    await label.tagNameOf().should.equal('span')
    await label.classesOf().should.include('label')
    await label.textOf().should.equal('Close')
    await the(isVisuallyHidden(label.element)).should.be.true()
    await fixture('close').textOf().should.equal('× Close')
    await a11yAudit() // the button has the hidden label as its accessible name
  })

  test('@as renders another tag', async function () {
    await render(
      <template>
        <VisuallyHidden @as="h2" data-test-heading>Settings</VisuallyHidden>
      </template>,
    )
    const heading = fixture('heading')
    await heading.tagNameOf().should.equal('h2')
    await heading.textOf().should.equal('Settings')
    await the(isVisuallyHidden(heading.element)).should.be.true()
    await a11yAudit()
  })

  test('the modifier hides any element, and puts its styles back', async function () {
    class State {
      @tracked hidden = true
    }
    const state = new State()
    await render(
      <template>
        <label
          for="q"
          style="color: red; margin: 4px"
          data-test-label
          {{(if state.hidden visuallyHidden)}}
        >
          Search
        </label>
        <input id="q" type="search" />
      </template>,
    )
    const hidden = fixture('label').element
    await the(isVisuallyHidden(hidden)).should.be.true()
    // its other styles stay
    await the(hidden.style.color).should.equal('red')
    await the(hidden.style.margin).should.equal('-1px')
    await a11yAudit()

    state.hidden = false
    await settled()
    // the same element
    await the(fixture('label').element).should.equal(hidden)
    await the(isVisuallyHidden(hidden)).should.be.false()
    // the style it replaced is back
    await the(hidden.style.margin).should.equal('4px')
    // and the ones it added are gone
    await the(hidden.style.position).should.equal('')
  })

  test('parts inside it still belong to the component around it', async function () {
    await render(
      <template>
        <button type="button" data-test-jn="close-button">
          <VisuallyHidden data-test-jn-part="label">Close</VisuallyHidden>
        </button>
      </template>,
    )
    const closeButton = new CloseButton()
    await closeButton.textOf(closeButton.part('label')).should.equal('Close')
    await a11yAudit()
  })
})
