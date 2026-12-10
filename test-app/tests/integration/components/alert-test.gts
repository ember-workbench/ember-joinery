import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { rendering } from 'test-app/tests/helpers/rendering'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { run } from 'axe-core'
import { CircleAlert, CircleCheck, Info } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Alert, Button, Icon, type AlertVariant } from '@ember-joinery/ember'
import { AlertHarness, ButtonHarness, the } from '@ember-joinery/test-support'
import { AlertParts } from 'test-app/tests/helpers/harnesses/components/alert'

const VARIANTS: AlertVariant[] = ['default', 'destructive']

/** A rendered length in pixels. */
const px = (value: string) => Number.parseFloat(value)

/** The colour schemes: the theme's `:root` tokens, and its `.dark` ones. */
const SCHEMES = ['light', 'dark'] as const

/** WCAG AA's contrast for text under 18pt (24px), or under 14pt (18.66px) when bold. */
const AA = 4.5

/** What `var(--destructive)` computes to inside an element, to compare with a rendered colour. */
function destructiveColor(element: Element): string {
  const probe = document.createElement('span')
  probe.style.color = 'var(--destructive)'
  element.append(probe)
  const color = getComputedStyle(probe).color
  probe.remove()
  return color
}

module('Integration | components | alert', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders upstream classes and data attributes on every part', async function () {
    await render(
      <template>
        <Alert as |a|>
          <Icon @icon={{Info}} />
          <a.Title>Heads up!</a.Title>
          <a.Description>
            You can add components and dependencies to your app using the cli.
          </a.Description>
          <a.Action><Button @variant="outline">Enable</Button></a.Action>
        </Alert>
      </template>,
    )
    const alert = new AlertParts()

    await alert.tagNameOf().should.equal('div')
    await alert.classesOf().should.include('jn-alert')
    // the marker the title rule looks for
    await alert.classesOf().should.include('group/alert')
    await alert.classesOf().should.include('jn-alert-variant-default')
    await alert.attributeOf('element', 'data-slot').should.equal('alert')
    await alert.attributeOf('element', 'role').should.equal('alert')
    await alert.attributeOf('element', 'data-variant').should.equal('default')
    await alert.attributeOf('element', 'data-test-jn').should.equal('alert')
    await alert.classesOf('titlePart').should.include('jn-alert-title')
    await alert.attributeOf('titlePart', 'data-slot').should.equal('alert-title')
    await alert.classesOf('descriptionPart').should.include('jn-alert-description')
    await alert.attributeOf('descriptionPart', 'data-slot').should.equal('alert-description')
    await alert.classesOf('action').should.include('jn-alert-action')
    await alert.attributeOf('action', 'data-slot').should.equal('alert-action')
    await alert.read('title').should.equal('Heads up!')
    await alert
      .read('description')
      .should.equal('You can add components and dependencies to your app using the cli.')
    await alert.read('variant').should.equal('default')
    await alert.read('role').should.equal('alert')
    await alert.read('hasIcon').should.be.true()
    await alert.find(ButtonHarness).read('label').should.equal('Enable')
    await a11yAudit()
  })

  test('every variant renders its class and data attribute', async function () {
    await render(
      <template>
        {{#each VARIANTS as |variant|}}
          <Alert @variant={{variant}} @name={{variant}} as |a|>
            <a.Title>{{variant}}</a.Title>
          </Alert>
        {{/each}}
      </template>,
    )
    for (const variant of VARIANTS) {
      const alert = new AlertHarness(variant)
      await alert.read('variant').should.equal(variant)
      await alert.classesOf().should.include(`jn-alert-variant-${variant}`)
    }
    await the(AlertHarness.findAll()).should.have.length(VARIANTS.length)
    await a11yAudit()
  })

  test('its style sheet lays it out and colours it, without Tailwind', async function () {
    await render(
      <template>
        <Alert @name="plain" as |a|>
          <a.Title>Plain</a.Title>
          <a.Description>No icon, no action.</a.Description>
        </Alert>
        <Alert @name="icon" as |a|>
          <Icon @icon={{CircleCheck}} />
          <a.Title>With an icon</a.Title>
          <a.Description>The icon takes the first column.</a.Description>
        </Alert>
        <Alert @name="destructive" @variant="destructive" as |a|>
          <a.Title>Destructive</a.Title>
          <a.Description>In the destructive colour.</a.Description>
        </Alert>
        <Alert @name="action" as |a|>
          <a.Title>With an action</a.Title>
          <a.Action><Button @size="xs">Enable</Button></a.Action>
        </Alert>
      </template>,
    )
    const plain = new AlertParts('plain')
    await plain.styleOf('element', 'display').should.equal('grid')
    await plain.styleOf('element', 'box-sizing').should.equal('border-box')
    // border
    await plain.styleOf('element', 'border-top-width').should.equal('1px')
    await plain.styleOf('element', 'border-top-style').should.equal('solid')
    // rounded-lg: the theme's --radius
    await plain.styleOf('element', 'border-top-left-radius').should.equal('10px')
    // px-2.5
    await plain.styleOf('element', 'padding-left').should.equal('10px')
    // py-2
    await plain.styleOf('element', 'padding-top').should.equal('8px')
    // text-sm
    await plain.styleOf('element', 'font-size').should.equal('14px')
    await plain.styleOf('element', 'position').should.equal('relative')
    // gap-0.5
    await plain.styleOf('element', 'row-gap').should.equal('2px')
    // font-medium
    await plain.styleOf('titlePart', 'font-weight').should.equal('500')
    // the description is muted
    await plain
      .styleOf('descriptionPart', 'color')
      .should.not.equal(await plain.styleOf('titlePart', 'color'))

    const icon = new AlertParts('icon')
    const columns = (await icon.styleOf('element', 'grid-template-columns')).split(' ')
    // an icon makes two columns
    await the(columns).should.have.length(2)
    // the icon, size-4
    await the(columns[0]).should.equal('16px')
    // gap-x-2
    await icon.styleOf('element', 'column-gap').should.equal('8px')
    await icon.styleOf('icon', 'width').should.equal('16px')
    // col-start-2
    await icon.styleOf('titlePart', 'grid-column-start').should.equal('2')

    const destructive = new AlertHarness('destructive')
    // the destructive text colour
    await destructive
      .styleOf('element', 'color')
      .should.not.equal(await plain.styleOf('element', 'color'))

    const action = new AlertHarness('action')
    // pe-18 leaves room for the action
    await action.styleOf('element', 'padding-right').should.equal('72px')
    await action.styleOf('action', 'position').should.equal('absolute')
    // top-2
    await action.styleOf('action', 'top').should.equal('8px')
    // end-2
    await action.styleOf('action', 'right').should.equal('8px')
    await a11yAudit()
  })

  test("a destructive alert's description meets WCAG AA's 4.5:1, light and dark", async function () {
    // Upstream gives the description 90% of --destructive: 4.49:1 on --card in the light themes.
    // Joinery gives it the full colour. axe measures each description alone, and must measure
    // it: an audit lets a colour that axe cannot compute pass as `incomplete`.
    await render(
      <template>
        {{#each SCHEMES as |scheme|}}
          <div class={{scheme}}>
            <Alert @variant="destructive" @name={{scheme}} as |a|>
              <Icon @icon={{CircleAlert}} />
              <a.Title>Payment failed</a.Title>
              <a.Description>
                Your payment could not be processed. Please check your payment method and try again.
              </a.Description>
            </Alert>
          </div>
        {{/each}}
      </template>,
    )
    for (const scheme of SCHEMES) {
      const alert = new AlertParts(scheme)
      const results = await run(alert.descriptionPart, { runOnly: ['color-contrast'] })
      // in each scheme, axe measured its colours
      await the(results.incomplete).should.have.length(0)
      const measured = [...results.passes, ...results.violations].flatMap(rule => rule.nodes)
      // axe checked the description
      await the(measured).should.have.length(1)
      const ratio = Number(measured[0]?.any[0]?.data?.contrastRatio)
      // the ratio is at least 4.5:1
      await the(ratio).should.not.be.below(AA)
      // the description is the full --destructive
      await alert.styleOf('descriptionPart', 'color').should.equal(destructiveColor(alert.element))
    }
    await a11yAudit()
  })

  test('it takes attributes, a class and @as on every part', async function () {
    await render(
      <template>
        <Alert @as="section" @name="notice" class="mine" role="status" aria-live="polite" as |a|>
          <a.Title @as="h2" class="title">Saved</a.Title>
          <a.Description @as="p" id="saved-description">Your changes are saved.</a.Description>
          <a.Action @as="span">Undo</a.Action>
        </Alert>
      </template>,
    )
    const alert = new AlertParts('notice')
    await alert.tagNameOf().should.equal('section')
    await alert.classesOf().should.include('mine')
    await alert.classesOf().should.include('jn-alert')
    // the caller's attributes win
    await alert.attributeOf('element', 'role').should.equal('status')
    await alert.attributeOf('element', 'aria-live').should.equal('polite')
    await alert.read('role').should.equal('status')
    await alert.tagNameOf('titlePart').should.equal('h2')
    await alert.classesOf('titlePart').should.include('title')
    await alert.classesOf('titlePart').should.include('jn-alert-title')
    await alert.tagNameOf('descriptionPart').should.equal('p')
    await alert.attributeOf('descriptionPart', 'id').should.equal('saved-description')
    await alert.classesOf('descriptionPart').should.include('jn-alert-description')
    await alert.tagNameOf('action').should.equal('span')
    await alert.read('title').should.equal('Saved')
    await a11yAudit()
  })

  test('keyboard: an alert takes no focus of its own; its action is in the tab order', async function () {
    // The APG alert pattern: an alert doesn't move focus or need a key, so it interrupts no one.
    await render(
      <template>
        <Alert as |a|>
          <a.Title>Dark mode is now available</a.Title>
          <a.Action><Button @name="enable">Enable</Button></a.Action>
        </Alert>
      </template>,
    )
    const alert = new AlertHarness()
    // not in the tab order
    await the(alert.element.tabIndex).should.equal(-1)
    // rendering it doesn't take focus
    await alert.isFocusedAt().should.be.false()
    const enable = new ButtonHarness('enable')
    await the(enable.element.tabIndex).should.equal(0)
    await enable.focus()
    await enable.read('isFocused').should.be.true()
    await a11yAudit()
  })

  test('the part modifiers make your own elements its parts, as the components do', async function () {
    await render(
      <template>
        <Alert @name="components" as |a|>
          <a.Title data-case="component">Title</a.Title>
          <a.Description data-case="component">Description</a.Description>
          <a.Action data-case="component">Action</a.Action>
        </Alert>
        <Alert @name="modifiers" as |a|>
          <div data-case="modifier" {{a.title}}>Title</div>
          <div data-case="modifier" {{a.description}}>Description</div>
          <div data-case="modifier" {{a.action}}>Action</div>
        </Alert>
      </template>,
    )
    // The parts of each alert, in the order of the template.
    const partsOf = (name: string) =>
      ['title', 'description', 'action'].map(part => new AlertHarness(name).part(part))
    const components = partsOf('components')
    const modifiers = partsOf('modifiers')
    await the(components).should.have.length(3)
    for (const [index, component] of components.entries()) {
      // each part: the same
      await the(rendering(modifiers[index]!)).should.eql(rendering(component))
    }
    const alert = new AlertParts('modifiers')
    // the harness finds them
    await alert.read('title').should.equal('Title')
    await alert.read('description').should.equal('Description')
    // styled as a title
    await alert.styleOf('titlePart', 'font-weight').should.equal('500')
    await a11yAudit()
  })

  test('RTL: the icon, the text and the action change sides', async function () {
    await render(
      <template>
        <Alert @name="ltr" as |a|>
          <Icon @icon={{CircleCheck}} />
          <a.Title>Payment successful</a.Title>
          <a.Action><Button @size="xs">View</Button></a.Action>
        </Alert>
        <DirectionProvider @dir="rtl">
          <Alert @name="rtl" as |a|>
            <Icon @icon={{CircleCheck}} />
            <a.Title>تم الدفع بنجاح</a.Title>
            <a.Action><Button @size="xs">عرض</Button></a.Action>
          </Alert>
        </DirectionProvider>
      </template>,
    )
    const ltr = new AlertParts('ltr')
    const rtl = new AlertParts('rtl')
    const left = async (alert: AlertParts, key: 'icon' | 'titlePart') =>
      (await alert.boxOf(alert[key])).left

    // left to right, the icon is left of the title
    await the(await left(ltr, 'icon')).should.be.below(await left(ltr, 'titlePart'))
    // right to left, the icon is right of the title
    await the(await left(rtl, 'icon')).should.be.above(await left(rtl, 'titlePart'))
    // pe-18 on the right
    await the(px(await ltr.styleOf('element', 'padding-right'))).should.equal(72)
    // pe-18 on the left
    await the(px(await rtl.styleOf('element', 'padding-left'))).should.equal(72)
    await the(px(await rtl.styleOf('element', 'padding-right'))).should.equal(10)
    // end-2: right to left, the action sits on the left
    await rtl.styleOf('action', 'left').should.equal('8px')
    await rtl.styleOf('element', 'text-align').should.equal('start')
    await a11yAudit()
  })

  test('the harness reads an alert without a title, an icon or a description', async function (assert) {
    await render(
      <template>
        <Alert @name="bare">Just text</Alert>
      </template>,
    )
    const bare = new AlertHarness('bare')
    // no title
    await bare.read('title').should.equal('')
    await bare.read('description').should.equal('')
    await bare.read('hasIcon').should.be.false()
    await bare.read('text').should.equal('Just text')
    assert.throws(() => new AlertHarness('missing').element, /no alert "missing" found/)
    await a11yAudit()
  })
})
