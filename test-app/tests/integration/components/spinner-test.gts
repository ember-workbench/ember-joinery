import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Loader, LoaderCircle, Plus, type IconNode } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Button, Icon, Spinner } from '@ember-joinery/ember'
import { ButtonHarness, IconHarness, the } from '@ember-joinery/test-support'
import { SpinnerHarness } from 'test-app/tests/helpers/harnesses/components/spinner'

/** The paths a lucide icon is drawn with. */
function lucidePaths(icon: IconNode): string[] {
  return (icon[2] ?? [])
    .filter(([tag]) => tag === 'path')
    .map(([, attributes]) => String(attributes['d']))
}

module('Integration | components | spinner', function (hooks) {
  setupRenderingTest(hooks)

  test('it is a turning loader-circle with the status role', async function () {
    await render(
      <template>
        <Spinner />
        <Spinner @name="saving" @label="Saving" data-icon="inline-start" />
      </template>,
    )
    const spinner = new SpinnerHarness()
    await spinner.read('role').should.equal('status')
    // an English default
    await spinner.read('label').should.equal('Loading')
    await spinner.tagNameOf().should.equal('svg')
    await spinner.classesOf().should.include('jn-spinner')
    await spinner.classesOf().should.include('lucide')
    // the size- marker upstream's svg:not([class*='size-']) rules look for
    await spinner.classesOf().should.include('jn-size-4')
    await spinner.attributeOf('element', 'data-slot').should.equal('spinner')
    await spinner.attributeOf('element', 'data-test-jn').should.equal('spinner')
    await spinner.attributeOf('element', 'aria-hidden').should.be.null()
    // lucide's loader-circle
    await spinner.read('paths').should.eql(lucidePaths(LoaderCircle))
    // size-4
    await spinner.styleOf('element', 'width').should.equal('16px')
    // size-4
    await spinner.styleOf('element', 'height').should.equal('16px')
    // animate-spin
    await spinner.styleOf('element', 'animation-name').should.include('spin')
    await spinner.styleOf('element', 'animation-duration').should.not.equal('0s')

    const saving = new SpinnerHarness('saving')
    await saving.read('label').should.equal('Saving')
    await saving.attributeOf('element', 'data-icon').should.equal('inline-start')
    await a11yAudit()
  })

  test('@icon turns another icon, and a class sizes it', async function () {
    // An app's own CSS, unlayered: it wins over Joinery's layer, as upstream's size-* classes do.
    const sheet = document.createElement('style')
    sheet.textContent = '.spinner-large { width: 32px; height: 32px; }'
    document.head.append(sheet)
    try {
      await render(
        <template>
          <Spinner @name="loader" @icon={{Loader}} />
          <Spinner @name="large" class="spinner-large" />
        </template>,
      )
      const loader = new SpinnerHarness('loader')
      // lucide's loader
      await loader.read('paths').should.eql(lucidePaths(Loader))
      await loader.read('role').should.equal('status')
      await loader.read('label').should.equal('Loading')
      await loader.classesOf().should.include('jn-spinner')
      await loader.attributeOf('element', 'data-slot').should.equal('spinner')
      await loader.styleOf('element', 'animation-name').should.include('spin')

      const large = new SpinnerHarness('large')
      await large.classesOf().should.include('spinner-large')
      await large.classesOf().should.include('jn-spinner')
      await large.styleOf('element', 'width').should.equal('32px')
      await large.styleOf('element', 'height').should.equal('32px')
      await a11yAudit()
    } finally {
      sheet.remove()
    }
  })

  test("it keeps its own size in a small Button, which sizes only icons that don't have one", async function () {
    await render(
      <template>
        <Button @name="xs" @size="xs" disabled><Spinner />Saving</Button>
        <Button @name="icon" @size="xs" aria-label="Add"><Icon @icon={{Plus}} /></Button>
      </template>,
    )
    const spinner = new ButtonHarness('xs').find(SpinnerHarness)
    // size-4, as upstream
    await spinner.styleOf('element', 'width').should.equal('16px')
    const icon = new ButtonHarness('icon').find(IconHarness)
    // xs's size-3 for an icon
    await icon.styleOf('element', 'width').should.equal('12px')
    await a11yAudit()
  })

  test('in a Button, it takes the inline-start side, and right to left that is the right', async function () {
    await render(
      <template>
        <Button @name="ltr" disabled><Spinner data-icon="inline-start" />Saving</Button>
        <DirectionProvider @dir="rtl">
          <Button @name="rtl" disabled><Spinner data-icon="inline-start" />جاري الحفظ</Button>
        </DirectionProvider>
      </template>,
    )
    for (const [name, onTheLeft] of [
      ['ltr', true],
      ['rtl', false],
    ] as const) {
      const button = new ButtonHarness(name)
      const box = await button.boxOf()
      const spinner = await button.find(SpinnerHarness).boxOf()
      // its side, for each direction
      await the(spinner.left < box.left + box.width / 2).should.equal(onTheLeft)
      await button.find(SpinnerHarness).styleOf('element', 'width').should.equal('16px')
    }
    // The narrower padding goes on the spinner's side (has-data-[icon=inline-start]:ps-2).
    await new ButtonHarness('ltr').styleOf('element', 'padding-left').should.equal('8px')
    await new ButtonHarness('rtl').styleOf('element', 'padding-right').should.equal('8px')
    await a11yAudit()
  })
})
