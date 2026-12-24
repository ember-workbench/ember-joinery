import { module, test } from 'qunit'
import { setupApplicationTest } from 'test-app/tests/helpers'
import { currentURL, visit } from '@ember/test-helpers'
import { array } from '@ember/helper'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Link } from '@ember-joinery/primitives/link'
import { LinkHarness, setupRouting, the } from '@ember-joinery/test-support'

/** The names of the links that are current now (`aria-current`), in document order. */
function current(): string[] {
  return LinkHarness.findAll()
    .filter(link => link.isCurrent)
    .map(link => link.element.getAttribute('data-test-jn-name')!)
}

module('Application | primitives | Link', function (hooks) {
  setupApplicationTest(hooks)

  test('the link to the current route is active, and a click is a transition', async function () {
    setupRouting(this.owner, function () {
      this.route('foo')
      this.route('bar')
    })
    this.owner.register(
      'template:application',
      <template>
        <nav aria-label="Pages">
          <Link @name="foo" @href="/foo">Foo</Link>
          <Link @name="bar" @href="/bar">Bar</Link>
          <Link @name="home" @href="/">Home</Link>
        </nav>
      </template>,
    )
    await visit('/')
    const home = new LinkHarness('home')
    await the(current()).should.eql(['home'])
    await home.read('current').should.equal('page')
    await home.attributeOf('element', 'data-active').should.equal('true')
    await new LinkHarness('foo').attributeOf('element', 'data-active').should.be.null()

    await new LinkHarness('foo').follow()
    // routed, without properLinks
    await the(currentURL()).should.equal('/foo')
    await the(current()).should.eql(['foo'])
    await new LinkHarness('bar').follow()
    await the(current()).should.eql(['bar'])
    await home.follow()
    await the(current()).should.eql(['home'])
    await a11yAudit()
  })

  test('@activeOnSubPaths: active below its route too, with aria-current="true"', async function () {
    setupRouting(this.owner, function () {
      this.route('foo', function () {
        this.route('a')
        this.route('b')
      })
    })
    this.owner.register(
      'template:application',
      <template>
        <nav aria-label="Pages">
          <Link @name="a" @href="/foo/a">a</Link>
          <Link @name="b" @href="/foo/b">b</Link>
          <Link @name="foo" @href="/foo">Foo</Link>
          <Link @name="section" @href="/foo" @activeOnSubPaths={{true}}>Foo section</Link>
        </nav>
      </template>,
    )
    await visit('/')
    await the(current()).should.eql([])

    await visit('/foo')
    await the(current()).should.eql(['foo', 'section'])
    await new LinkHarness('a').follow()
    await the(current()).should.eql(['a', 'section'])
    // the page itself
    await new LinkHarness('a').read('current').should.equal('page')
    // the section it is in
    await new LinkHarness('section').read('current').should.equal('true')
    await new LinkHarness('b').follow()
    await the(current()).should.eql(['b', 'section'])
    await a11yAudit()
  })

  test('with a rootURL', async function () {
    setupRouting(
      this.owner,
      function () {
        this.route('foo')
      },
      { rootURL: '/some-root/' },
    )
    this.owner.register(
      'template:application',
      <template>
        <nav aria-label="Pages">
          <Link @name="foo" @href="/some-root/foo">Foo</Link>
          <Link @name="home" @href="/some-root/">Home</Link>
        </nav>
      </template>,
    )
    await visit('/')
    await the(current()).should.eql(['home'])
    await new LinkHarness('foo').follow()
    await the(current()).should.eql(['foo'])
    await a11yAudit()
  })

  test('@includeActiveQueryParams: all of them, or the ones named', async function () {
    setupRouting(this.owner, function () {
      this.route('foo')
    })
    this.owner.register(
      'template:application',
      <template>
        <nav aria-label="Pages">
          <Link
            @name="one"
            @href="/foo?hello=2&there=3"
            @includeActiveQueryParams={{true}}
          >One</Link>
          <Link
            @name="two"
            @href="/foo?hello=1&there=4"
            @includeActiveQueryParams={{true}}
          >Two</Link>
          <Link
            @name="hello-2"
            @href="/foo?hello=2&there=9"
            @includeActiveQueryParams={{array "hello"}}
          >Hello 2</Link>
          <Link @name="plain" @href="/foo">Plain</Link>
        </nav>
      </template>,
    )
    await visit('/')
    await the(current()).should.eql([])

    await new LinkHarness('one').follow()
    // the path alone, for plain
    await the(current()).should.eql(['one', 'hello-2', 'plain'])
    await new LinkHarness('two').follow()
    await the(current()).should.eql(['two', 'plain'])
    await a11yAudit()
  })

  test('dynamic segments', async function () {
    setupRouting(this.owner, function () {
      this.route('post', { path: '/posts/:id' })
    })
    this.owner.register(
      'template:application',
      <template>
        <nav aria-label="Posts">
          <Link @name="one" @href="/posts/1">One</Link>
          <Link @name="two" @href="/posts/2">Two</Link>
        </nav>
      </template>,
    )
    await visit('/posts/1')
    await the(current()).should.eql(['one'])
    await new LinkHarness('two').follow()
    await the(current()).should.eql(['two'])
    await a11yAudit()
  })

  test('an @href on another origin is an ExternalLink, never active', async function () {
    setupRouting(this.owner, function () {})
    this.owner.register(
      'template:application',
      <template>
        <nav aria-label="Links">
          <Link @name="mdn" @href="https://developer.mozilla.org" class="ref" as |a|>
            MDN
            {{#if a.isExternal}}<span aria-hidden="true">↗</span>{{/if}}
            {{if a.isActive "active"}}
          </Link>
          <Link @name="home" @href="/" as |a|>
            Home
            {{#if a.isExternal}}<span aria-hidden="true">↗</span>{{/if}}
            {{if a.isActive "(here)"}}
          </Link>
        </nav>
      </template>,
    )
    await visit('/')
    const mdn = new LinkHarness('mdn')
    await mdn.attributeOf('element', 'data-test-jn').should.equal('link')
    await mdn.classesOf('element').should.include('ref')
    // opens a new tab, isolated
    await the(mdn.opensInNewTab && mdn.isIsolated).should.be.true()
    // yields isExternal, and never isActive
    await mdn.read('text').should.equal('MDN ↗')
    await mdn.read('isCurrent').should.be.false()

    const home = new LinkHarness('home')
    await home.read('opensInNewTab').should.be.false()
    // yields isActive
    await home.read('text').should.equal('Home (here)')
    await home.read('href').should.equal('/')
    await a11yAudit()
  })
})
