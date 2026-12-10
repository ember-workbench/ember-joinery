import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  Breadcrumb,
  BreadcrumbSeparator,
  breadcrumbSeparatorAria,
} from '@ember-joinery/primitives/breadcrumb'
import { BreadcrumbHarness, the } from '@ember-joinery/test-support'
import { Breadcrumbs } from 'test-app/tests/helpers/harnesses/primitives/breadcrumb'

module('Integration | primitives | breadcrumb', function (hooks) {
  setupRenderingTest(hooks)

  test('it is a named nav around an ordered list, as ember-primitives', async function () {
    await render(
      <template>
        <Breadcrumb class="mine" as |b|>
          <li><a href="#home">Home</a></li>
          <b.Separator>/</b.Separator>
          <li><a href="#docs">Docs</a></li>
          <b.Separator>/</b.Separator>
          <li aria-current="page">Breadcrumb</li>
        </Breadcrumb>
      </template>,
    )
    const breadcrumb = new Breadcrumbs()
    await breadcrumb.tagNameOf('element').should.equal('nav')
    await breadcrumb.classesOf('element').should.include('mine')
    // ember-primitives' default
    await breadcrumb.attributeOf('element', 'aria-label').should.equal('Breadcrumb')
    // no styles, so no slot
    await breadcrumb.attributeOf('element', 'data-slot').should.be.null()
    await breadcrumb.read('lists').should.have.length(1)
    await breadcrumb.read('listItems').should.have.length(5)
    await breadcrumb.read('label').should.equal('Breadcrumb')
    // the separators are left out
    await breadcrumb.read('items').should.eql(['Home', 'Docs', 'Breadcrumb'])
    await breadcrumb.read('links').should.eql(['Home', 'Docs'])
    await breadcrumb.read('current').should.equal('Breadcrumb')
    await a11yAudit()
  })

  test('a separator is a list item assistive technology skips, showing its block', async function () {
    await render(
      <template>
        <Breadcrumb @label="You are here" as |b|>
          <li><a href="#home">Home</a></li>
          <b.Separator class="slash">/</b.Separator>
          <li aria-current="page">Docs</li>
        </Breadcrumb>
      </template>,
    )
    const breadcrumb = new BreadcrumbHarness()
    // @label names it
    await breadcrumb.read('label').should.equal('You are here')
    const [separator] = breadcrumb.separators
    await breadcrumb.tagNameOf(separator!).should.equal('li')
    await breadcrumb.classesOf(separator!).should.include('slash')
    await breadcrumb.textOf(separator!).should.equal('/')
    await breadcrumb.attributeOf(separator!, 'role').should.equal('presentation')
    await breadcrumb.attributeOf(separator!, 'aria-hidden').should.equal('true')
    await breadcrumb.read('separators').should.have.length(1)
    await a11yAudit()
  })

  test('the separator stands alone, and its ARIA is a function, for an element of your own', async function () {
    await render(
      <template>
        <nav aria-label="Path" data-test-jn="breadcrumb">
          <ol>
            <li><a href="#home">Home</a></li>
            <BreadcrumbSeparator @as="li">›</BreadcrumbSeparator>
            <li aria-current="page">Docs</li>
          </ol>
        </nav>
      </template>,
    )
    const breadcrumb = new BreadcrumbHarness()
    await breadcrumb.attributeOf(breadcrumb.separators[0]!, 'aria-hidden').should.equal('true')
    await breadcrumb.read('items').should.eql(['Home', 'Docs'])
    await the(breadcrumbSeparatorAria()).should.eql({ role: 'presentation', 'aria-hidden': 'true' })
    await a11yAudit()
  })

  test('the harness follows a link, and finds the current page', async function (assert) {
    let followed = ''
    const follow = (event: Event) => {
      event.preventDefault()
      followed = (event.currentTarget as HTMLAnchorElement).textContent!.trim()
    }
    await render(
      <template>
        <Breadcrumb @name="path" as |b|>
          <li><a href="#home" {{on "click" follow}}>Home</a></li>
          <b.Separator>/</b.Separator>
          <li><a href="#docs" {{on "click" follow}}>Docs</a></li>
          <b.Separator>/</b.Separator>
          <li><span aria-current="page">Breadcrumb</span></li>
        </Breadcrumb>
      </template>,
    )
    const breadcrumb = new BreadcrumbHarness('path')
    await breadcrumb.clickLink('Docs')
    await the(followed).should.equal('Docs')
    await breadcrumb.attributeOf(breadcrumb.link('Home'), 'href').should.equal('#home')
    await breadcrumb.read('current').should.equal('Breadcrumb')
    await breadcrumb.read('isCollapsed').should.be.false()
    assert.throws(() => breadcrumb.link('Nowhere'), /no link "Nowhere" in breadcrumb "path"/)
    await a11yAudit()
  })
})
