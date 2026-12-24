import { module, test } from 'qunit'
import { setupApplicationTest } from 'test-app/tests/helpers'
import { currentURL, settled, visit, waitUntil } from '@ember/test-helpers'
import { setTesting } from '@ember/debug'
import { LinkTo } from '@ember/routing'
import Route from '@ember/routing/route'
import type RouterService from '@ember/routing/router-service'
import type Owner from '@ember/owner'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { NavigationStack } from '@ember-joinery/ember'
import { NavigationStackHarness, setupRouting, the } from '@ember-joinery/test-support'
import { Contacts } from 'test-app/tests/helpers/harnesses/application/navigation-stack'

/** The routes of a contacts app: a list, a contact, and a screen to edit the contact. */
function contacts(owner: Owner): RouterService {
  const router = setupRouting(owner, function () {
    this.route('contacts', function () {
      this.route('contact', { path: '/:id' }, function () {
        this.route('edit')
      })
    })
    this.route('about')
  })
  // The app's own application template is the live demo: the test registers its own.
  owner.register(
    'template:application',
    <template>
      <NavigationStack @name="contacts" @root="contacts" as |stack|>
        <stack.BackButton />
        {{outlet}}
      </NavigationStack>
    </template>,
  )
  owner.register(
    'template:contacts/index',
    <template>
      <h1>Contacts</h1>
      <LinkTo @route="contacts.contact" @model="7">Ada</LinkTo>
    </template>,
  )
  owner.register(
    'template:contacts/contact/index',
    <template>
      <h1>Ada</h1>
      <LinkTo @route="contacts.contact.edit">Edit</LinkTo>
    </template>,
  )
  owner.register(
    'template:contacts/contact/edit',
    <template>
      <h1>Edit Ada</h1>
    </template>,
  )
  owner.register(
    'template:about',
    <template>
      <h1>About</h1>
    </template>,
  )
  return router
}

module('Application | components | navigation-stack', function (hooks) {
  setupApplicationTest(hooks)

  test('nested routes are the stack: links push, and back goes to the parent route', async function () {
    contacts(this.owner)
    await visit('/contacts')
    const stack = new Contacts()
    // a trailing index does not count
    await stack.read('depth').should.equal(0)
    await stack.read('canGoBack').should.be.false()
    await stack.read('backButton').should.be.null()

    await stack.follow('Ada')
    await the(currentURL()).should.equal('/contacts/7')
    await stack.read('depth').should.equal(1)
    await stack.read('direction').should.equal('push')
    await stack.read('backLabel').should.equal('Back')

    await stack.follow('Edit')
    await the(currentURL()).should.equal('/contacts/7/edit')
    await stack.read('depth').should.equal(2)
    await stack.read('direction').should.equal('push')

    await stack.back()
    // the parent route, with its dynamic segment
    await the(currentURL()).should.equal('/contacts/7')
    await stack.read('depth').should.equal(1)
    await stack.read('direction').should.equal('pop')

    await stack.back()
    await the(currentURL()).should.equal('/contacts')
    await stack.read('depth').should.equal(0)
    await stack.textOf('heading').should.equal('Contacts')
    await a11yAudit()
  })

  test('a deep link still has a back, to the parent route and not to the history', async function () {
    contacts(this.owner)
    await visit('/contacts/7/edit')
    const stack = new Contacts()
    await stack.read('depth').should.equal(2)
    await stack.read('canGoBack').should.be.true()
    await stack.back()
    await the(currentURL()).should.equal('/contacts/7')
    await a11yAudit()
  })

  test('a route outside @root is depth 0', async function () {
    contacts(this.owner)
    await visit('/about')
    const stack = new Contacts()
    await stack.read('depth').should.equal(0)
    await stack.read('canGoBack').should.be.false()
    await a11yAudit()
  })

  test('in a test, the stack leaves the transition alone', async function () {
    const router = contacts(this.owner)
    await visit('/contacts')
    let aborted = 0
    router.on('routeWillChange', transition => {
      if (transition.isAborted) aborted++
    })
    await router.transitionTo('contacts.contact', '7')
    // settled() can wait for the one transition
    await the(aborted).should.equal(0)
    await the(currentURL()).should.equal('/contacts/7')
    await a11yAudit()
  })

  /*
   * The stack starts no view transition in a test, because settled() cannot wait for the
   * browser to call back. These tests turn the test mode off, as in an app, and wait for the
   * URL themselves.
   */
  module('as in an app, with view transitions', function (hooks) {
    /** No view transition runs: the stack animates one at a time, and the next can start. */
    const idle = () =>
      waitUntil(() => !new Contacts().inViewTransition, {
        timeout: 5000,
      })

    hooks.beforeEach(async () => {
      await idle()
      setTesting(false)
    })
    hooks.afterEach(() => setTesting(true))

    const arrives = async (url: string) => {
      await waitUntil(() => currentURL() === url, { timeout: 5000 })
      await idle()
      await settled()
    }

    test('a change of depth runs again inside a view transition', async function () {
      // this browser has View Transitions
      await the('startViewTransition' in document).should.be.true()
      const router = contacts(this.owner)
      await visit('/contacts')
      const stack = new Contacts()
      const seen: string[] = []
      router.on('routeWillChange', transition => {
        if (transition.to && transition.to.name !== transition.from?.name) {
          seen.push(transition.to.name)
        }
      })

      // The attribute is there only while the stack's own view transition runs.
      let marked = 0
      const observer = new MutationObserver(() => {
        if (stack.element.hasAttribute('data-transitioning')) marked++
      })
      observer.observe(stack.element, { attributeFilter: ['data-transitioning'] })
      await stack.attributeOf('element', 'data-transitioning').should.be.null()

      await stack.follow('Ada')
      await arrives('/contacts/7')
      observer.disconnect()
      // the stack had the attribute during its view transition
      await the(marked).should.equal(1)
      // and not after it
      await stack.attributeOf('element', 'data-transitioning').should.be.null()
      // a listener sees it two times: the stack aborted the transition, then ran it again
      await the(seen).should.eql(['contacts.contact.index', 'contacts.contact.index'])
      await stack.read('depth').should.equal(1)
      await stack.read('direction').should.equal('push')

      await stack.back()
      await arrives('/contacts')
      await the(seen.slice(2)).should.eql(['contacts.index', 'contacts.index'])
      await stack.read('direction').should.equal('pop')
      await a11yAudit()
    })

    test('a redirected or aborted transition does not leave the stack pending', async function () {
      const router = contacts(this.owner)
      this.owner.register(
        'route:contacts.contact.edit',
        class extends Route {
          beforeModel() {
            router.transitionTo('about')
          }
        },
      )
      await visit('/contacts/7')
      const stack = new Contacts()
      await stack.follow('Edit')
      await arrives('/about')
      // the redirect ends
      await stack.read('depth').should.equal(0)

      // The promise of the transition that the stack aborts rejects, as the guide says.
      router.transitionTo('contacts.contact', '7').catch(() => {})
      await arrives('/contacts/7')
      let refuse = true
      let refused = 0
      router.on('routeWillChange', transition => {
        if (!refuse || transition.to?.name !== 'contacts.index') return
        refused++
        transition.abort()
      })
      await stack.back()
      // The first time is the transition that the stack aborts; the second is its new try.
      await waitUntil(() => refused === 2, { timeout: 5000 })
      await arrives('/contacts/7')
      // the abort stands
      await the(currentURL()).should.equal('/contacts/7')
      await stack.read('depth').should.equal(1)

      refuse = false
      await stack.back()
      await arrives('/contacts')
      // and the next transition still runs in a view transition
      await stack.read('depth').should.equal(0)
      await a11yAudit()
    })
  })

  test('@animated={{false}} leaves the transition alone', async function () {
    const router = contacts(this.owner)
    this.owner.register(
      'template:application',
      <template>
        <NavigationStack @root="contacts" @animated={{false}}>{{outlet}}</NavigationStack>
      </template>,
    )
    await visit('/contacts')
    let aborted = 0
    router.on('routeWillChange', transition => {
      if (transition.isAborted) aborted++
    })
    await router.transitionTo('contacts.contact', '7')
    await settled()
    await the(currentURL()).should.equal('/contacts/7')
    // the same transition ends
    await the(aborted).should.equal(0)
    await new NavigationStackHarness().read('depth').should.equal(1)
    await a11yAudit()
  })
})
