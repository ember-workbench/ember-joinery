import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import {
  isElement,
  isNewable,
  isNonNullableObject,
  isString,
  type Newable,
} from '@ember-joinery/primitives/narrowing'

class Point {
  x = 0
}

module('Integration | primitives | narrowing', function (hooks) {
  setupRenderingTest(hooks)

  test('isString', async function () {
    await the(isString('')).should.be.true()
    await the(isString('text')).should.be.true()
    await the(isString(1)).should.be.false()
    await the(isString(undefined)).should.be.false()
    // a String object is not a string
    await the(isString(new String('boxed'))).should.be.false()
    await a11yAudit()
  })

  test('isNonNullableObject', async function () {
    await the(isNonNullableObject({})).should.be.true()
    await the(isNonNullableObject([])).should.be.true()
    await the(isNonNullableObject(new Point())).should.be.true()
    await the(isNonNullableObject(null)).should.be.false()
    await the(isNonNullableObject(undefined)).should.be.false()
    await the(isNonNullableObject('text')).should.be.false()
    // a class is a function, not an object
    await the(isNonNullableObject(Point)).should.be.false()

    const value: unknown = { x: 1 }
    // `in` type-checks once narrowed
    await the(isNonNullableObject(value) && 'x' in value).should.be.true()
    await a11yAudit()
  })

  test('isElement, in templates too', async function () {
    await the(isElement(document.createElement('div'))).should.be.true()
    await the(
      isElement(document.createElementNS('http://www.w3.org/2000/svg', 'svg')),
    ).should.be.true()
    await the(isElement(document.createTextNode('text'))).should.be.false()
    // something shaped a little like one is not
    await the(isElement({ nodeType: 1 })).should.be.false()
    await the(isElement(null)).should.be.false()

    const frame = document.createElement('iframe')
    document.body.append(frame)
    const foreign = frame.contentDocument!.createElement('p')
    // another window's element counts
    await the(isElement(foreign)).should.be.true()
    frame.remove()

    const element = document.createElement('span')
    await render(
      <template>
        <span data-test-result>{{if (isElement element) "an element" "not one"}}</span>
      </template>,
    )
    await new FixtureHarness('result').textOf().should.equal('an element')
    await a11yAudit()
  })

  test('isNewable tells a class from a function', async function () {
    await the(isNewable(Point)).should.be.true()
    // an arrow function
    await the(isNewable(() => new Point())).should.be.false()
    // an object
    await the(isNewable(Point.prototype)).should.be.false()
    await the(isNewable(undefined)).should.be.false()

    const make = (definition: Newable<Point> | (() => Point)) =>
      isNewable<Point>(definition) ? new definition() : definition()
    await the(make(Point).x).should.equal(0)
    await the(make(() => Object.assign(new Point(), { x: 3 })).x).should.equal(3)
    await a11yAudit()
  })
})
