import { module, test } from 'qunit'
import { flexAlignment, setupRenderingTest } from 'test-app/tests/helpers'
import { rendering } from 'test-app/tests/helpers/rendering'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { finishTransitions, shadowReach } from 'test-app/tests/helpers/shadow'
import { render, rerender, settled } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Copy, Search } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  Icon,
  InputGroup,
  Kbd,
  Popover,
  Tooltip,
  inputGroupAddonAttributes,
  inputGroupAddonClasses,
  inputGroupButtonAttributes,
  inputGroupButtonClasses,
} from '@ember-joinery/ember'
import {
  ButtonHarness,
  InputGroupHarness,
  InputHarness,
  TextareaHarness,
  tab,
  the,
} from '@ember-joinery/test-support'

const px = (value: string) => Number.parseFloat(value)

/** The audit, but for Kbd's keys, whose upstream colours fall short of AA (see the Kbd page). */
const BUT_THE_KEYS = {
  include: [['#ember-testing-container']],
  exclude: [['[data-slot="kbd"]']],
}

module('Integration | components | input-group', function (hooks) {
  setupRenderingTest(hooks)

  test("it renders upstream's group, control, addons and text, with their classes and data attributes", async function () {
    await render(
      <template>
        <InputGroup @name="search" as |g|>
          <g.Input @name="query" placeholder="Search..." />
          <g.Addon><Icon @icon={{Search}} /></g.Addon>
          <g.Addon @align="inline-end"><g.Text>12 results</g.Text></g.Addon>
        </InputGroup>
      </template>,
    )
    const search = new InputGroupHarness('search')
    await search.tagNameOf().should.equal('div')
    await search.classesOf().should.include('jn-input-group')
    // the marker its parts look for
    await search.classesOf().should.include('group/input-group')
    await search.attributeOf('element', 'role').should.equal('group')
    await search.attributeOf('element', 'data-slot').should.equal('input-group')
    await search.tagNameOf('control').should.equal('input')
    await search.classesOf('control').should.include('jn-input')
    await search.classesOf('control').should.include('jn-input-group-input')
    await search.attributeOf('control', 'data-slot').should.equal('input-group-control')
    await search.attributeOf('control', 'placeholder').should.equal('Search...')
    // an Input, for its harness
    await the(new InputHarness('query').element).should.equal(search.control)
    await search.read('aligns').should.eql(['inline-start', 'inline-end'])
    const start = search.addon()
    await search.classesOf(start).should.include('jn-input-group-addon')
    await search.classesOf(start).should.include('jn-input-group-addon-align-inline-start')
    await search.attributeOf(start, 'role').should.equal('group')
    await search.attributeOf(start, 'data-slot').should.equal('input-group-addon')
    await search.attributeOf(start, 'data-align').should.equal('inline-start')
    await search
      .classesOf(search.addon('inline-end'))
      .should.include('jn-input-group-addon-align-inline-end')
    await search.read('texts').should.eql(['12 results'])
    const text = search.part('text')
    await search.classesOf(text).should.include('jn-input-group-text')
    await search.tagNameOf(text).should.equal('span')
    await search.attributeOf(text, 'data-slot').should.be.null()
    await search.read('addonText', 'inline-end').should.equal('12 results')
    await search.read('icons').should.have.length(1)
    await search.read('label').should.equal('Search...')
    await a11yAudit()
  })

  test('its style sheet draws one field around the control and its addons', async function () {
    await render(
      <template>
        <div style="width: 320px">
          <InputGroup @name="search" as |g|>
            <g.Input placeholder="Search..." />
            <g.Addon><Icon @icon={{Search}} /></g.Addon>
            <g.Addon @align="inline-end">12 results</g.Addon>
          </InputGroup>
        </div>
      </template>,
    )
    const search = new InputGroupHarness('search')
    await search.styleOf('element', 'display').should.equal('flex')
    // h-8
    await search.styleOf('element', 'height').should.equal('32px')
    // w-full
    await search.styleOf('element', 'width').should.equal('320px')
    await search.styleOf('element', 'border-top-width').should.equal('1px')
    // rounded-lg: the theme's --radius
    await search.styleOf('element', 'border-top-left-radius').should.equal('10px')

    // the control has no border of its own
    await search.styleOf('control', 'border-top-width').should.equal('0px')
    // nor a shadow
    await the(shadowReach(search.control)).should.equal(0)
    await search.styleOf('control', 'background-color').should.equal('rgba(0, 0, 0, 0)')
    // flex-1
    await search.styleOf('control', 'flex-grow').should.equal('1')
    // ps-1.5 beside an inline-start addon
    await search.styleOf('control', 'padding-left').should.equal('6px')
    // pe-1.5 beside an inline-end addon
    await search.styleOf('control', 'padding-right').should.equal('6px')

    const start = search.addon('inline-start')
    const end = search.addon('inline-end')
    // order-first, though it comes after
    await the(Number(await search.styleOf(start, 'order'))).should.be.below(0)
    // order-last
    await the(Number(await search.styleOf(end, 'order'))).should.be.above(0)
    await the((await search.boxOf(start)).right).should.not.be.above(
      (await search.boxOf('control')).left,
    )
    // ps-2
    await search.styleOf(start, 'padding-left').should.equal('8px')
    // pe-2
    await search.styleOf(end, 'padding-right').should.equal('8px')
    // text-sm
    await search.styleOf(start, 'font-size').should.equal('14px')
    // its icon is size-4
    await search.styleOf(search.icons[0]!, 'width').should.equal('16px')
    await search.styleOf(start, 'cursor').should.equal('text')

    await the(shadowReach(search.element)).should.equal(0)
    const border = await search.styleOf('element', 'border-top-color')
    await search.focus()
    // the control's focus rings the group: ring-3
    await the(shadowReach(search.element)).should.equal(3)
    // border-ring
    await the(finishTransitions(search.element).borderTopColor).should.not.equal(border)
    await a11yAudit()
  })

  test('block addons stack the group, above and below a textarea', async function () {
    await render(
      <template>
        <InputGroup @name="comment" as |g|>
          <g.Textarea @name="body" placeholder="Write a comment..." />
          <g.Addon @align="block-end">
            <g.Text>0/280</g.Text>
            <g.Button @variant="default" @size="sm" class="ml-auto">Post</g.Button>
          </g.Addon>
          <g.Addon @align="block-start"><g.Text>script.js</g.Text></g.Addon>
        </InputGroup>
      </template>,
    )
    const comment = new InputGroupHarness('comment')
    await comment.tagNameOf('control').should.equal('textarea')
    await comment.classesOf('control').should.include('jn-input-group-textarea')
    await the(new TextareaHarness('body').element).should.equal(comment.control)
    // has-[>[data-align=block-*]]:flex-col
    await comment.styleOf('element', 'flex-direction').should.equal('column')
    // h-auto
    await comment.styleOf('element', 'height').should.not.equal('32px')
    // resize-none
    await comment.styleOf('control', 'resize').should.equal('none')
    // py-2
    await comment.styleOf('control', 'padding-top').should.equal('8px')
    const top = await comment.boxOf(comment.addon('block-start'))
    const bottom = await comment.boxOf(comment.addon('block-end'))
    const box = await comment.boxOf('control')
    // block-start: above
    await the(top.bottom).should.not.be.above(box.top)
    // block-end: below
    await the(bottom.top).should.not.be.below(box.bottom)
    await the(
      flexAlignment(await comment.styleOf(comment.addon('block-end'), 'justify-content')),
    ).should.equal('flex-start')
    // w-full
    await the(Math.round(bottom.width)).should.equal(Math.round(box.width))

    await comment.clickAddon('block-start')
    // upstream's addon focuses an input, not a textarea
    await comment.read('isFocused').should.be.false()
    await a11yAudit()
  })

  test('a press on an addon focuses the input, but not on a button in it', async function () {
    let copies = 0
    const copy = () => copies++
    await render(
      <template>
        <InputGroup @name="url" as |g|>
          <g.Input placeholder="https://x.com/shadcn" readonly />
          <g.Addon @align="inline-end">
            <g.Text>Copy</g.Text>
            <g.Button @size="icon-xs" @name="copy" aria-label="Copy" {{on "click" copy}}>
              <Icon @icon={{Copy}} />
            </g.Button>
          </g.Addon>
        </InputGroup>
      </template>,
    )
    const url = new InputGroupHarness('url')
    const button = new ButtonHarness('copy')
    await button.click()
    await the(copies).should.equal(1)
    // the button keeps its press
    await url.read('isFocused').should.be.false()
    await url.locate(url.part('text')).click()
    // the addon focuses the input
    await url.read('isFocused').should.be.true()
    await a11yAudit()
  })

  test("the group's buttons: ghost and xs, on a Button at its default size", async function () {
    await render(
      <template>
        <InputGroup as |g|>
          <g.Input aria-label="Query" />
          <g.Addon @align="inline-end">
            <g.Button @name="xs">Search</g.Button>
            <g.Button @name="icon-xs" @size="icon-xs" aria-label="Copy">
              <Icon @icon={{Copy}} />
            </g.Button>
            <g.Button @name="icon-sm" @size="icon-sm" @variant="secondary" aria-label="Copy">
              <Icon @icon={{Copy}} />
            </g.Button>
            <g.Button @name="sm" @size="sm" type="submit">Go</g.Button>
          </g.Addon>
        </InputGroup>
      </template>,
    )
    const xs = new ButtonHarness('xs')
    await xs.classesOf().should.include('jn-button')
    await xs.classesOf().should.include('jn-button-variant-ghost')
    // upstream's keeps its size off the Button
    await xs.classesOf().should.include('jn-button-size-default')
    await xs.classesOf().should.include('jn-input-group-button')
    await xs.classesOf().should.include('jn-input-group-button-size-xs')
    await xs.attributeOf('element', 'data-size').should.equal('xs')
    await xs.attributeOf('element', 'data-variant').should.equal('ghost')
    await xs.attributeOf('element', 'type').should.equal('button')
    // h-6
    await xs.styleOf('element', 'height').should.equal('24px')
    // px-1.5
    await xs.styleOf('element', 'padding-left').should.equal('6px')
    // flex, over inline-flex
    await xs.styleOf('element', 'display').should.equal('flex')
    // shadow-none
    await the(shadowReach(xs.element)).should.equal(0)

    const iconXs = new ButtonHarness('icon-xs')
    // size-6
    await iconXs.styleOf('element', 'width').should.equal('24px')
    // p-0
    await iconXs.styleOf('element', 'padding-left').should.equal('0px')
    const iconSm = new ButtonHarness('icon-sm')
    // size-8
    await iconSm.styleOf('element', 'width').should.equal('32px')
    await iconSm.read('variant').should.equal('secondary')
    const sm = new ButtonHarness('sm')
    // its own type wins
    await sm.attributeOf('element', 'type').should.equal('submit')
    // Nova has no sm rule: Button's
    await sm.styleOf('element', 'height').should.equal('32px')
    await a11yAudit()
  })

  test("a button in an overlay's root in an addon gets the margin a button directly there does", async function () {
    await render(
      <template>
        <InputGroup @name="direct" as |g|>
          <g.Input aria-label="Direct" />
          <g.Addon @align="inline-start">
            <g.Button @size="icon-xs" aria-label="Copy"><Icon @icon={{Copy}} /></g.Button>
          </g.Addon>
          <g.Addon @align="inline-end">
            <g.Button @size="icon-xs" aria-label="Search"><Icon @icon={{Search}} /></g.Button>
          </g.Addon>
        </InputGroup>
        <InputGroup @name="through" as |g|>
          <g.Input aria-label="Through" />
          <g.Addon @align="inline-start">
            <Tooltip as |t|>
              <g.Button @size="icon-xs" aria-label="Copy" {{t.trigger}}><Icon
                  @icon={{Copy}}
                /></g.Button>
              <t.Content>Copy</t.Content>
            </Tooltip>
          </g.Addon>
          <g.Addon @align="inline-end">
            <Popover as |p|>
              <g.Button @size="icon-xs" aria-label="Search" {{p.trigger}}><Icon
                  @icon={{Search}}
                /></g.Button>
              <p.Content aria-label="Search">Results</p.Content>
            </Popover>
          </g.Addon>
        </InputGroup>
        <InputGroup @name="text" as |g|>
          <g.Input aria-label="Text" />
          <g.Addon @align="inline-end">
            <Popover as |p|>
              <a href="#help" {{p.trigger}}>Help</a>
              <p.Content aria-label="Help">More</p.Content>
            </Popover>
          </g.Addon>
        </InputGroup>
      </template>,
    )
    /** The margin of a group's addon at `align`. */
    const margin = (group: string, align: 'inline-start' | 'inline-end') => {
      const harness = new InputGroupHarness(group)
      return harness.styleOf(harness.addon(align), `margin-${align}`)
    }
    // Nova's has-[>button]:ms-[-0.3rem]
    await margin('direct', 'inline-start').should.equal('-4.8px')
    // Nova's has-[>button]:me-[-0.3rem]
    await margin('direct', 'inline-end').should.equal('-4.8px')
    // through a Tooltip's root
    await margin('through', 'inline-start').should.equal('-4.8px')
    // through a Popover's root
    await margin('through', 'inline-end').should.equal('-4.8px')
    // not for a trigger that is no button (a link)
    await margin('text', 'inline-end').should.equal('0px')
    await a11yAudit()
  })

  test('aria-invalid and disabled on the control style the whole group', async function () {
    await render(
      <template>
        <InputGroup @name="plain" as |g|><g.Input aria-label="Plain" /></InputGroup>
        <InputGroup @name="invalid" as |g|>
          <g.Input aria-label="Invalid" aria-invalid="true" />
        </InputGroup>
        <InputGroup @name="disabled" as |g|>
          <g.Input aria-label="Disabled" disabled />
          <g.Addon><Icon @icon={{Search}} /></g.Addon>
        </InputGroup>
      </template>,
    )
    const plain = new InputGroupHarness('plain')
    const invalid = new InputGroupHarness('invalid')
    await invalid.read('isInvalid').should.be.true()
    // a destructive border
    await invalid
      .styleOf('element', 'border-top-color')
      .should.not.equal(await plain.styleOf('element', 'border-top-color'))
    // and ring
    await the(shadowReach(invalid.element)).should.equal(3)
    // around the group, not the input
    await the(shadowReach(invalid.control)).should.equal(0)

    const disabled = new InputGroupHarness('disabled')
    await disabled.read('isDisabled').should.be.true()
    // has-disabled:opacity-50
    await disabled.styleOf('element', 'opacity').should.equal('0.5')
    await a11yAudit()
  })

  test('controlled and uncontrolled, as its Input and Textarea', async function () {
    class State {
      @tracked query = 'ada'
    }
    const state = new State()
    const setQuery = (value: string) => (state.query = value.toLowerCase())
    await render(
      <template>
        <InputGroup @name="theirs" as |g|>
          <g.Input @value={{state.query}} @onValueChange={{setQuery}} aria-label="Query" />
        </InputGroup>
        <InputGroup @name="own" as |g|>
          <g.Textarea @defaultValue="Draft" aria-label="Notes" />
        </InputGroup>
      </template>,
    )
    const theirs = new InputGroupHarness('theirs')
    await theirs.fillIn('GRACE')
    await theirs.read('value').should.equal('grace')
    state.query = 'linus'
    await settled()
    await theirs.read('value').should.equal('linus')
    const own = new InputGroupHarness('own')
    await own.read('value').should.equal('Draft')
    await own.typeIn('!')
    await own.read('value').should.equal('Draft!')
    await a11yAudit()
  })

  test('the keyboard: focus moves from the control through its addons, in DOM order', async function () {
    await render(
      <template>
        <InputGroup as |g|>
          <g.Input aria-label="Query" />
          <g.Addon><g.Button @name="first">One</g.Button></g.Addon>
          <g.Addon @align="inline-end"><g.Button @name="second">Two</g.Button></g.Addon>
        </InputGroup>
      </template>,
    )
    const group = new InputGroupHarness()
    await group.focus()
    await tab()
    // the inline-start addon, after
    await new ButtonHarness('first').isFocusedAt().should.be.true()
    await tab()
    await new ButtonHarness('second').isFocusedAt().should.be.true()
    await a11yAudit()
  })

  test('its modifiers make your own elements its parts, the same as its components', async function () {
    await render(
      <template>
        <InputGroup as |g|>
          <g.Input @name="a" aria-label="A" data-case="input-component" />
          <g.Addon @align="inline-end" data-case="addon-component">
            <g.Text data-case="text-component">x</g.Text>
            <g.Button @size="icon-xs" @name="b" data-case="button-component">b</g.Button>
          </g.Addon>
        </InputGroup>
        <InputGroup as |g|>
          <input aria-label="A" data-case="input-modifier" {{g.input name="a"}} />
          <div data-case="addon-modifier" {{g.addon align="inline-end"}}>
            <span data-case="text-modifier" {{g.text}}>x</span>
            <button
              type="button"
              data-case="button-modifier"
              {{g.button size="icon-xs" name="b"}}
            >b</button>
          </div>
        </InputGroup>
        <InputGroup @name="custom" as |g|>
          <textarea aria-label="Custom" class="custom" {{g.control}}></textarea>
          <g.Addon @align="block-end">Submit</g.Addon>
        </InputGroup>
      </template>,
    )
    for (const name of ['input', 'addon', 'text', 'button']) {
      // each part (name): the same
      await the(rendering(FixtureHarness.byCase(`${name}-component`).element)).should.eql(
        rendering(FixtureHarness.byCase(`${name}-modifier`).element),
      )
    }
    // Not `addon` or `button`: a local by an element's name turns the template's into a call.
    // Before 7.1, Ember gives a part rendered through `As` `ember-view` too; rendering() leaves
    // that out.
    const addonElement = FixtureHarness.byCase('addon-component')
    await the(rendering(addonElement.element).classes).should.eql(
      inputGroupAddonClasses({ align: 'inline-end' }).split(' ').sort(),
    )
    for (const [name, value] of Object.entries(
      inputGroupAddonAttributes({ align: 'inline-end' }),
    )) {
      // each attribute (name)
      await addonElement.attributeOf('element', name).should.equal(value)
    }
    const buttonElement = FixtureHarness.byCase('button-component')
    await the(rendering(buttonElement.element).classes).should.eql(
      inputGroupButtonClasses({ size: 'icon-xs' }).split(' ').sort(),
    )
    const attributes = inputGroupButtonAttributes({ size: 'icon-xs', name: 'b' })
    for (const [name, value] of Object.entries(attributes)) {
      // each attribute (name)
      await buttonElement.attributeOf('element', name).should.equal(value ?? null)
    }
    const custom = new InputGroupHarness('custom')
    await custom.classesOf('control').should.include('custom')
    await custom.attributeOf('control', 'data-slot').should.equal('input-group-control')
    await custom.focus()
    // a custom control rings it too
    await the(shadowReach(custom.element)).should.equal(3)
    await rerender()
    await a11yAudit()
  })

  test('@as renders each part as another tag', async function () {
    await render(
      <template>
        <InputGroup @as="section" @name="tags" as |g|>
          <g.Input aria-label="Website" />
          <g.Addon @as="span" @align="inline-start">
            <g.Text @as="strong">https://</g.Text>
          </g.Addon>
          <g.Addon @align="inline-end">
            <g.Button @as="a" @name="docs" href="#docs">Docs</g.Button>
            <g.Button @name="copy">Copy</g.Button>
          </g.Addon>
        </InputGroup>
      </template>,
    )
    const group = new InputGroupHarness('tags')
    await group.tagNameOf().should.equal('section')
    await group.classesOf().should.include('jn-input-group')
    await group.attributeOf('element', 'role').should.equal('group')
    const [start] = group.addons
    await group.tagNameOf(start!).should.equal('span')
    await group.classesOf(start!).should.include('jn-input-group-addon')
    await group.attributeOf(start!, 'data-align').should.equal('inline-start')
    // the text part in the first addon
    await group.tagNameOf(group.part('text')).should.equal('strong')
    const docs = new ButtonHarness('docs')
    await docs.tagNameOf().should.equal('a')
    await docs.classesOf().should.include('jn-input-group-button')
    await docs.attributeOf('element', 'href').should.equal('#docs')
    // a link has no type
    await docs.attributeOf('element', 'type').should.be.null()
    const copy = new ButtonHarness('copy')
    await copy.tagNameOf().should.equal('button')
    await copy.attributeOf('element', 'type').should.equal('button')
    await group.clickAddon('inline-start')
    // an addon of another tag still focuses the input
    await group.read('isFocused').should.be.true()
    await a11yAudit()
  })

  test('RTL: inline-start is on the right, and the padding follows', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <InputGroup as |g|>
            <g.Input placeholder="بحث..." />
            <g.Addon><Icon @icon={{Search}} /></g.Addon>
            <g.Addon @align="inline-end"><Kbd>⌘K</Kbd></g.Addon>
          </InputGroup>
        </DirectionProvider>
      </template>,
    )
    const group = new InputGroupHarness()
    const start = await group.boxOf(group.addon('inline-start'))
    const control = await group.boxOf('control')
    const end = await group.boxOf(group.addon('inline-end'))
    // inline-start: on the right
    await the(start.left).should.not.be.below(control.right)
    // inline-end: on the left
    await the(end.right).should.not.be.above(control.left)
    // ps-2
    await group.styleOf(group.addon('inline-start'), 'padding-right').should.equal('8px')
    // ps-1.5
    await the(px(await group.styleOf('control', 'padding-right'))).should.equal(6)
    await a11yAudit(BUT_THE_KEYS)
  })
})
