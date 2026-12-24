import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { unlocalized } from 'test-app/tests/helpers/pseudo'
import { Stack } from 'test-app/tests/helpers/harnesses/components/navigation-stack'
import { render, rerender } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { NavigationStack } from '@ember-joinery/ember'
import {
  NavigationStackHarness,
  pseudoTranslator,
  sendPointer,
  setupTranslator,
  tab,
  the,
} from '@ember-joinery/test-support'

/** The screens of a stack that the test owns: `@depth` and `@onBack`. */
class Screens {
  @tracked depth = 0
  backs = 0
  push = () => this.depth++
  back = () => {
    this.backs++
    this.depth--
  }
}

module('Integration | components | navigation-stack', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a wrapper at depth 0 where no router has started', async function () {
    await render(
      <template>
        <NavigationStack @name="contacts" @root="contacts" as |stack|>
          <stack.BackButton />
          <p>Depth {{stack.depth}}, {{stack.direction}}, {{if stack.canGoBack "back" "root"}}</p>
        </NavigationStack>
      </template>,
    )
    const stack = new NavigationStackHarness('contacts')
    await stack.tagNameOf('element').should.equal('div')
    await stack.attributeOf('element', 'data-jn-navigation-stack').should.not.be.null()
    await stack.attributeOf('element', 'data-test-jn-wrapper').should.not.be.null()
    await stack.attributeOf('element', 'data-depth').should.equal('0')
    await stack.attributeOf('element', 'data-direction').should.equal('push')
    await stack.attributeOf('element', 'data-edge-swipe').should.be.null()
    await stack.textOf('element').should.equal('Depth 0, push, root')
    await stack.read('depth').should.equal(0)
    await stack.read('canGoBack').should.be.false()
    await stack.read('direction').should.equal('push')
    // no back button on the first screen
    await stack.read('backButton').should.be.null()
    await stack.read('backLabel').should.equal('')
    await stack.attributeOf('element', 'data-transitioning').should.be.null()
    // the content has the view transition name only while its own transition runs
    await stack.styleOf('content', 'view-transition-name').should.equal('none')
    await a11yAudit()
  })

  test('the back button of the harness is the one of this stack, not of a stack in it', async function () {
    await render(
      <template>
        <NavigationStack @name="outer" @depth={{0}} as |outer|>
          <outer.BackButton />
          <NavigationStack @name="inner" @depth={{1}} as |inner|>
            <inner.BackButton @label="Inner back" />
          </NavigationStack>
        </NavigationStack>
      </template>,
    )
    const outer = new NavigationStackHarness('outer')
    // the outer stack shows none
    await outer.read('backButton').should.be.null()
    await outer.read('backLabel').should.equal('')
    await new NavigationStackHarness('inner').read('backLabel').should.equal('Inner back')
    await a11yAudit()
  })

  test('@depth and @onBack control it, and the direction follows the depth', async function () {
    const screens = new Screens()
    await render(
      <template>
        <NavigationStack @depth={{screens.depth}} @onBack={{screens.back}} as |stack|>
          <stack.BackButton />
          <p>Depth {{stack.depth}}</p>
        </NavigationStack>
      </template>,
    )
    const stack = new NavigationStackHarness()
    await stack.read('canGoBack').should.be.false()

    screens.push()
    screens.push()
    await rerender()
    await stack.read('depth').should.equal(2)
    await stack.read('canGoBack').should.be.true()
    await stack.read('direction').should.equal('push')
    await stack.read('backLabel').should.equal('Back')
    await stack.tagNameOf('backButton').should.equal('button')
    await stack.attributeOf('backButton', 'type').should.equal('button')

    await stack.back()
    // @onBack runs in place of the router
    await the(screens.backs).should.equal(1)
    await stack.read('depth').should.equal(1)
    await stack.read('direction').should.equal('pop')

    screens.push()
    await rerender()
    await stack.read('direction').should.equal('push')
    await a11yAudit()
  })

  test('the back button: @label, @always, and the keyboard reaches it', async function () {
    const screens = new Screens()
    await render(
      <template>
        <NavigationStack @name="always" @onBack={{screens.back}} as |stack|>
          <stack.BackButton @always={{true}} @label="Contacts" />
        </NavigationStack>
      </template>,
    )
    const stack = new Stack('always')
    await stack.read('backLabel').should.equal('Contacts')
    await stack.classesOf('backIcon').should.include('jn-rtl-flip')
    await stack.attributeOf('backIcon', 'aria-hidden').should.equal('true')
    await tab()
    // Tab stops on it
    await stack.isFocusedAt('backButton').should.be.true()
    await stack.back()
    await the(screens.backs).should.equal(1)
    await a11yAudit()
  })

  test('@animated={{false}} takes the view transition name away', async function () {
    await render(
      <template>
        <NavigationStack @animated={{false}}>Content</NavigationStack>
      </template>,
    )
    const stack = new NavigationStackHarness()
    await stack.attributeOf('element', 'data-animated').should.equal('false')
    await stack.styleOf('content', 'view-transition-name').should.equal('none')
    await a11yAudit()
  })

  test('an edge swipe goes back: touch and pen only, from the edge only', async function () {
    const screens = new Screens()
    screens.depth = 1
    await render(
      <template>
        <NavigationStack
          @depth={{screens.depth}}
          @onBack={{screens.back}}
          @edgeSwipe={{true}}
          style="min-height: 200px"
        >Content</NavigationStack>
      </template>,
    )
    const stack = new NavigationStackHarness()
    await stack.read('isEdgeSwipeActive').should.be.true()
    await stack.attributeOf('element', 'data-edge-swipe').should.not.be.null()
    await stack.styleOf('element', 'touch-action').should.equal('pan-y pinch-zoom')

    const { left, top } = await stack.boxOf()
    const swipe = async (from: number, to: number, pointerType: string) => {
      const init = { pointerType, clientY: top + 10 }
      await sendPointer(stack.element, 'pointerdown', { ...init, clientX: left + from })
      await sendPointer(stack.element, 'pointermove', { ...init, clientX: left + to })
      await sendPointer(stack.element, 'pointerup', { ...init, clientX: left + to })
    }
    await swipe(5, 150, 'mouse')
    // not a mouse
    await the(screens.backs).should.equal(0)
    await swipe(60, 200, 'touch')
    // not from the middle
    await the(screens.backs).should.equal(0)
    await swipe(5, 60, 'touch')
    // not a short move
    await the(screens.backs).should.equal(0)
    await swipe(5, 150, 'pen')
    // a pen from the edge
    await the(screens.backs).should.equal(1)

    screens.depth = 1
    await rerender()
    await stack.swipeBack()
    // a touch from the edge
    await the(screens.backs).should.equal(2)
    await stack.read('depth').should.equal(0)
    await stack.swipeBack()
    // nothing on the first screen
    await the(screens.backs).should.equal(2)
    await a11yAudit()
  })

  test('@edgeSwipe: off in a browser tab by default, and with false', async function () {
    const screens = new Screens()
    screens.depth = 1
    await render(
      <template>
        <NavigationStack
          @name="auto"
          @depth={{screens.depth}}
          @onBack={{screens.back}}
          style="min-height: 100px"
        >Auto</NavigationStack>
        <NavigationStack
          @name="off"
          @depth={{screens.depth}}
          @onBack={{screens.back}}
          @edgeSwipe={{false}}
          style="min-height: 100px"
        >Off</NavigationStack>
      </template>,
    )
    const auto = new NavigationStackHarness('auto')
    const off = new NavigationStackHarness('off')
    // the test runs in a tab: the browser keeps its gesture
    await auto.read('isEdgeSwipeActive').should.be.false()
    await off.read('isEdgeSwipeActive').should.be.false()
    await off.styleOf('element', 'touch-action').should.equal('auto')
    await auto.swipeBack()
    await off.swipeBack()
    await the(screens.backs).should.equal(0)
  })

  test('right to left, the edge is the right edge and the chevron points right', async function () {
    const screens = new Screens()
    screens.depth = 1
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <NavigationStack
            @depth={{screens.depth}}
            @onBack={{screens.back}}
            @edgeSwipe={{true}}
            style="min-height: 200px"
            as |stack|
          >
            <stack.BackButton @label="رجوع" />
          </NavigationStack>
        </DirectionProvider>
      </template>,
    )
    const stack = new Stack()
    await stack.styleOf('backIcon', 'rotate').should.equal('180deg')

    const { left, top } = await stack.boxOf()
    const init = { pointerType: 'touch', clientY: top + 10 }
    await sendPointer(stack.element, 'pointerdown', { ...init, clientX: left + 5 })
    await sendPointer(stack.element, 'pointermove', { ...init, clientX: left + 150 })
    await sendPointer(stack.element, 'pointerup', { ...init, clientX: left + 150 })
    // the left edge is the far edge
    await the(screens.backs).should.equal(0)

    await stack.swipeBack()
    // from the right edge, to the left
    await the(screens.backs).should.equal(1)
    await a11yAudit()
  })

  module('with the pseudo-locale', function (hooks) {
    setupTranslator(hooks, pseudoTranslator)

    test('every built-in string goes through the translator', async function () {
      await render(
        <template>
          <NavigationStack as |stack|>
            <stack.BackButton @always={{true}} />
          </NavigationStack>
        </template>,
      )
      await the(unlocalized()).should.eql([])
    })
  })
})
