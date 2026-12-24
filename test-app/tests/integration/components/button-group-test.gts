import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Minus, Plus } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  Button,
  ButtonGroup,
  Combobox,
  DropdownMenu,
  Icon,
  Input,
  InputGroup,
  Popover,
  Select,
  Tooltip,
  TooltipProvider,
  buttonGroupClasses,
} from '@ember-joinery/ember'
import {
  ButtonGroupHarness,
  ButtonHarness,
  DropdownMenuHarness,
  InputGroupHarness,
  InputHarness,
  SelectHarness,
  tab,
  the,
} from '@ember-joinery/test-support'
import { ComboboxHarness } from 'test-app/tests/helpers/harnesses/components/button-group'

/** A rendered length in pixels. */
const px = (value: string) => Number.parseFloat(value)

/** An element's four corner radii, in pixels: start-start, start-end, end-start, end-end. */
function corners(element: Element) {
  const style = getComputedStyle(element)
  return {
    topLeft: px(style.borderTopLeftRadius),
    topRight: px(style.borderTopRightRadius),
    bottomLeft: px(style.borderBottomLeftRadius),
    bottomRight: px(style.borderBottomRightRadius),
  }
}

module('Integration | components | button-group', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders a group with upstream classes and data attributes', async function () {
    await render(
      <template>
        <ButtonGroup aria-label="Actions" as |g|>
          <Button @variant="secondary">Copy</Button>
          <g.Separator />
          <Button @variant="secondary">Paste</Button>
        </ButtonGroup>
      </template>,
    )
    const group = new ButtonGroupHarness()
    await group.tagNameOf().should.equal('div')
    await group.attributeOf('element', 'role').should.equal('group')
    await group.classesOf().should.include('jn-button-group')
    await group.classesOf().should.include('group/button-group')
    await group.classesOf().should.include('jn-button-group-orientation-horizontal')
    await group.attributeOf('element', 'data-slot').should.equal('button-group')
    // as upstream's, only when @orientation is given
    await group.attributeOf('element', 'data-orientation').should.be.null()
    await group.read('role').should.equal('group')
    await group.read('label').should.equal('Actions')
    await group.read('orientation').should.equal('horizontal')
    await the(group.buttons.map(button => button.label)).should.eql(['Copy', 'Paste'])
    const [line] = group.separators
    await group.classesOf(line!).should.include('jn-button-group-separator')
    await group.attributeOf(line!, 'data-slot').should.equal('button-group-separator')
    // vertical by default, between buttons
    await group.attributeOf(line!, 'data-orientation').should.equal('vertical')
    // decorative, as upstream
    await group.attributeOf(line!, 'role').should.equal('none')
    // the primitive's: nothing in it is read
    await group.attributeOf(line!, 'aria-hidden').should.equal('true')
    await group.attributeOf(line!, 'aria-orientation').should.be.null()
    await the(buttonGroupClasses().split(' ')).should.eql([
      'jn-button-group',
      'group/button-group',
      'jn-button-group-orientation-horizontal',
    ])
    await a11yAudit()
  })

  test('horizontal: the buttons join, inner corners square and shared borders one line', async function () {
    await render(
      <template>
        <ButtonGroup aria-label="Pages">
          <Button @variant="outline" @name="first">One</Button>
          <Button @variant="outline" @name="middle">Two</Button>
          <Button @variant="outline" @name="last">Three</Button>
        </ButtonGroup>
      </template>,
    )
    const first = corners(new ButtonHarness('first').element)
    const middle = corners(new ButtonHarness('middle').element)
    const last = corners(new ButtonHarness('last').element)
    // the first keeps its start corners
    await the(first.topLeft).should.equal(10)
    // and squares its end
    await the(first.topRight).should.equal(0)
    // the middle is square
    await the(Object.values(middle)).should.eql([0, 0, 0, 0])
    await the(last.topLeft).should.equal(0)
    // the last keeps its end corners (rounded-e-lg!)
    await the(last.bottomRight).should.equal(10)

    const borderLeft = (name: string) =>
      new ButtonHarness(name).styleOf('element', 'border-left-width')
    await borderLeft('first').should.equal('1px')
    // border-s-0: one line between
    await borderLeft('middle').should.equal('0px')
    await borderLeft('last').should.equal('0px')
    const group = new ButtonGroupHarness()
    await group.styleOf('element', 'display').should.equal('flex')
    await group.styleOf('element', 'align-items').should.equal('stretch')
    const room = group.element.parentElement!.clientWidth
    // w-fit: as wide as its buttons
    await the(px(await group.styleOf('element', 'width'))).should.be.below(room)
    await a11yAudit()
  })

  test('vertical: a column, joined top to bottom', async function () {
    await render(
      <template>
        <ButtonGroup @orientation="vertical" aria-label="Media controls" @name="v">
          <Button @variant="outline" @size="icon" @name="plus" aria-label="Add">
            <Icon @icon={{Plus}} />
          </Button>
          <Button @variant="outline" @size="icon" @name="minus" aria-label="Remove">
            <Icon @icon={{Minus}} />
          </Button>
        </ButtonGroup>
      </template>,
    )
    const group = new ButtonGroupHarness('v')
    await group.read('orientation').should.equal('vertical')
    await group.classesOf().should.include('jn-button-group-orientation-vertical')
    await group.attributeOf('element', 'data-orientation').should.equal('vertical')
    await group.styleOf('element', 'flex-direction').should.equal('column')
    const plus = corners(new ButtonHarness('plus').element)
    const minus = corners(new ButtonHarness('minus').element)
    await the(plus.topLeft).should.equal(10)
    // the top button squares its bottom
    await the(plus.bottomLeft).should.equal(0)
    // the bottom one its top
    await the(minus.topRight).should.equal(0)
    await the(minus.bottomRight).should.equal(10)
    await new ButtonHarness('minus').styleOf('element', 'border-top-width').should.equal('0px')
    await a11yAudit()
  })

  test('nested groups sit apart, with a gap', async function () {
    await render(
      <template>
        <ButtonGroup aria-label="Mail" @name="outer">
          <ButtonGroup @name="a">
            <Button @variant="outline">Archive</Button>
            <Button @variant="outline">Report</Button>
          </ButtonGroup>
          <ButtonGroup @name="b">
            <Button @variant="outline">Snooze</Button>
          </ButtonGroup>
        </ButtonGroup>
      </template>,
    )
    const outer = new ButtonGroupHarness('outer')
    // gap-2
    await outer.styleOf('element', 'column-gap').should.equal('8px')
    await outer.read('groups').should.have.length(2)
    // the buttons of nested groups too
    await outer.read('buttons').should.have.length(3)
    await new ButtonGroupHarness('a').read('buttons').should.have.length(2)
    await a11yAudit()
  })

  test('the separator draws a 1px line in the input colour, and can be semantic', async function () {
    await render(
      <template>
        <ButtonGroup aria-label="Clipboard" @name="h" as |g|>
          <Button @variant="secondary" @size="sm">Copy</Button>
          <g.Separator />
          <Button @variant="secondary" @size="sm">Paste</Button>
        </ButtonGroup>
        <ButtonGroup @orientation="vertical" aria-label="Stack" @name="v" as |g|>
          <Button @variant="secondary">Up</Button>
          <g.Separator @orientation="horizontal" @decorative={{false}} />
          <Button @variant="secondary">Down</Button>
          <span {{g.separator orientation="vertical" decorative=false}}></span>
        </ButtonGroup>
      </template>,
    )
    const h = new ButtonGroupHarness('h')
    const [vertical] = h.separators
    // data-vertical:w-px
    await h.styleOf(vertical!, 'width').should.equal('1px')
    const buttonHeight = px(await h.buttons[0]!.styleOf('element', 'height'))
    // as tall as the buttons (self-stretch), less data-vertical:my-px
    await the(px(await h.styleOf(vertical!, 'height'))).should.equal(buttonHeight - 2)
    const probe = document.createElement('div')
    probe.style.backgroundColor = 'var(--input)'
    vertical!.parentElement!.append(probe)
    // bg-input
    await h
      .styleOf(vertical!, 'background-color')
      .should.equal(getComputedStyle(probe).backgroundColor)
    probe.remove()

    const v = new ButtonGroupHarness('v')
    const [horizontal, own] = v.separators
    await v.attributeOf(horizontal!, 'role').should.equal('separator')
    await v.attributeOf(horizontal!, 'data-orientation').should.equal('horizontal')
    // horizontal is the role's default
    await v.attributeOf(horizontal!, 'aria-orientation').should.be.null()
    await v.attributeOf(horizontal!, 'aria-hidden').should.be.null()
    // data-horizontal:h-px
    await v.styleOf(horizontal!, 'height').should.equal('1px')
    await v.classesOf(own!).should.include('jn-button-group-separator')
    await v.attributeOf(own!, 'role').should.equal('separator')
    await v.attributeOf(own!, 'aria-orientation').should.equal('vertical')
    await a11yAudit()
  })

  test('text sits on a muted tile, as a div, a label or your own element', async function () {
    await render(
      <template>
        <ButtonGroup aria-label="URL" @name="url" as |g|>
          <g.Text>https://</g.Text>
          <Button @variant="outline">Go</Button>
        </ButtonGroup>
        <ButtonGroup @name="label" as |g|>
          <g.Text @as="label" for="name">Name</g.Text>
          <input id="name" />
        </ButtonGroup>
        <ButtonGroup aria-label="Own" @name="own" as |g|>
          <span {{g.text}}>Own</span>
        </ButtonGroup>
      </template>,
    )
    const url = new ButtonGroupHarness('url')
    await url.read('texts').should.eql(['https://'])
    const text = url.part('text')
    await url.tagNameOf(text).should.equal('div')
    await url.classesOf(text).should.include('jn-button-group-text')
    // upstream's has none
    await url.attributeOf(text, 'data-slot').should.be.null()
    // bg-muted
    await url.styleOf(text, 'background-color').should.not.equal('rgba(0, 0, 0, 0)')
    await url.styleOf(text, 'border-top-width').should.equal('1px')
    await url.styleOf(text, 'font-weight').should.equal('500')
    // px-2.5
    await url.styleOf(text, 'padding-left').should.equal('10px')
    // joined to the button after it
    await the(corners(text).topRight).should.equal(0)

    const label = new ButtonGroupHarness('label')
    await label.tagNameOf(label.part('text')).should.equal('label')
    const own = new ButtonGroupHarness('own')
    await own.read('texts').should.eql(['Own'])
    await own.classesOf(own.part('text')).should.include('jn-button-group-text')
    await a11yAudit()
  })

  test('keyboard: Tab moves through the buttons, as the group has no keys of its own', async function () {
    await render(
      <template>
        <ButtonGroup aria-label="Actions">
          <Button @name="one">One</Button>
          <Button @name="two">Two</Button>
        </ButtonGroup>
        <Button @name="after">After</Button>
      </template>,
    )
    await new ButtonHarness('one').focus()
    await tab()
    await new ButtonHarness('two').read('isFocused').should.be.true()
    await tab()
    // and out of the group
    await new ButtonHarness('after').read('isFocused').should.be.true()
    await tab({ shift: true })
    await new ButtonHarness('two').read('isFocused').should.be.true()
    // a focused button rises (relative, z-10)
    await new ButtonHarness('two').styleOf('element', 'position').should.equal('relative')
    await a11yAudit()
  })

  test('RTL: the group joins from the right', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <ButtonGroup aria-label="Actions">
            <Button @variant="outline" @name="first">أرشفة</Button>
            <Button @variant="outline" @name="last">تقرير</Button>
          </ButtonGroup>
        </DirectionProvider>
      </template>,
    )
    const first = new ButtonHarness('first').element
    const last = new ButtonHarness('last').element
    const lastLeft = (await new ButtonHarness('last').boxOf()).left
    // the first on the right
    await the((await new ButtonHarness('first').boxOf()).left).should.be.above(lastLeft)
    // its start corners, on the right, stay round
    await the(corners(first).topRight).should.equal(10)
    await the(corners(first).topLeft).should.equal(0)
    // the last rounds its end, on the left
    await the(corners(last).topLeft).should.equal(10)
    // border-s-0 on the right
    await new ButtonHarness('last').styleOf('element', 'border-right-width').should.equal('0px')
    await a11yAudit()
  })

  test('the harness reads aria-labelledby, and the name it was given', async function (assert) {
    await render(
      <template>
        <span id="caption">Text formatting</span>
        <ButtonGroup aria-labelledby="caption" @name="formatting">
          <Button>Bold</Button>
        </ButtonGroup>
        <ButtonGroup @name="unnamed"><Button>Solo</Button></ButtonGroup>
      </template>,
    )
    await new ButtonGroupHarness('formatting').read('label').should.equal('Text formatting')
    await new ButtonGroupHarness('unnamed').read('label').should.equal('')
    await new ButtonGroupHarness('unnamed').read('separators').should.eql([])
    assert.throws(() => new ButtonGroupHarness('missing').element, /no button-group "missing"/)
    await a11yAudit()
  })

  test("an overlay's trigger joins the group through the overlay's root", async function () {
    await render(
      <template>
        <ButtonGroup aria-label="Conversation">
          <Button @variant="outline" @name="follow">Follow</Button>
          <DropdownMenu as |m|>
            <Button @variant="outline" @name="more" {{m.trigger}}>More</Button>
            <m.Content>
              <m.Item>Mute</m.Item>
            </m.Content>
          </DropdownMenu>
        </ButtonGroup>
      </template>,
    )
    const follow = new ButtonHarness('follow').element
    const more = new ButtonHarness('more')
    // Radix's root renders no element, so upstream's trigger is the group's child; Joinery's
    // root is an element with display: contents, and the group's rules reach through it.
    // the part before the root squares its end
    await the(corners(follow).topRight).should.equal(0)
    await the(corners(follow).bottomRight).should.equal(0)
    await the(corners(follow).topLeft).should.equal(10)
    // the trigger squares its start
    await the(corners(more.element).topLeft).should.equal(0)
    // one border between them
    await more.styleOf('element', 'border-left-width').should.equal('0px')
    // the last part rounds its end
    await the(corners(more.element).topRight).should.equal(10)

    const menu = new DropdownMenuHarness()
    await menu.open()
    // the menu's own corners are left alone
    await the(corners(menu.content!).topLeft).should.equal(corners(menu.content!).topRight)
    await the(corners(menu.content!).topLeft).should.not.equal(0)
    await a11yAudit()
  })

  test('roots side by side, in a column, and a tooltip in a provider', async function () {
    await render(
      <template>
        <ButtonGroup @orientation="vertical" aria-label="Zoom">
          <Tooltip as |t|>
            <Button @variant="outline" @name="in" {{t.trigger}}>In</Button>
            <t.Content>Zoom in</t.Content>
          </Tooltip>
          <Popover as |p|>
            <Button @variant="outline" @name="fit" {{p.trigger}}>Fit</Button>
            <p.Content>Fit to the window</p.Content>
          </Popover>
          <TooltipProvider>
            <Tooltip as |t|>
              <Button @variant="outline" @name="out" {{t.trigger}}>Out</Button>
              <t.Content>Zoom out</t.Content>
            </Tooltip>
          </TooltipProvider>
        </ButtonGroup>
      </template>,
    )
    const zoomIn = new ButtonHarness('in').element
    const fit = new ButtonHarness('fit')
    const zoomOut = new ButtonHarness('out')
    await the(corners(zoomIn).topLeft).should.equal(10)
    // joined below
    await the(corners(zoomIn).bottomLeft).should.equal(0)
    // the middle one is square at both ends
    await the([corners(fit.element).topLeft, corners(fit.element).bottomLeft]).should.eql([0, 0])
    await fit.styleOf('element', 'border-top-width').should.equal('0px')
    // two roots down, in a provider
    await the(corners(zoomOut.element).topLeft).should.equal(0)
    await zoomOut.styleOf('element', 'border-top-width').should.equal('0px')
    // the last rounds its bottom
    await the(corners(zoomOut.element).bottomLeft).should.equal(10)
    await a11yAudit()
  })

  test("a select's trigger joins the input after it, and fits its value", async function () {
    await render(
      <template>
        <ButtonGroup aria-label="Amount">
          <Select @defaultValue="$" as |s|>
            <s.Trigger aria-label="Currency">$</s.Trigger>
            <s.Content>
              <s.Item @value="$">$</s.Item>
              <s.Item @value="€">€</s.Item>
            </s.Content>
          </Select>
          <Input aria-label="Amount" placeholder="10.00" />
        </ButtonGroup>
      </template>,
    )
    const select = new SelectHarness()
    const input = new InputHarness()
    await the(corners(select.trigger).topRight).should.equal(0)
    await the(corners(input.element).topLeft).should.equal(0)
    await input.styleOf('element', 'border-left-width').should.equal('0px')
    await the(corners(input.element).topRight).should.equal(10)
    const inputWidth = (await input.boxOf()).width
    // w-fit: the trigger is as wide as its value
    await the((await select.boxOf('trigger')).width).should.be.below(inputWidth)
    await a11yAudit()
  })

  test("a combobox's input joins the group through the combobox's root", async function () {
    const frameworks = ['Next.js', 'SvelteKit', 'Nuxt.js']
    await render(
      <template>
        <ButtonGroup aria-label="Framework">
          <Button @variant="outline" @name="pick">Pick</Button>
          <Combobox @items={{frameworks}} as |c|>
            <c.Input placeholder="Select a framework" />
            <c.Content>
              <c.Empty>No items found.</c.Empty>
              <c.List as |item|>
                <c.Item @value={{item}}>{{item}}</c.Item>
              </c.List>
            </c.Content>
          </Combobox>
        </ButtonGroup>
      </template>,
    )
    const pick = new ButtonHarness('pick').element
    const combobox = new ComboboxHarness()
    // Base UI's root renders no element, so upstream's input group is the group's child.
    const group = combobox.inputGroup
    // the part before the root squares its end
    await the(corners(pick).topRight).should.equal(0)
    // the input group squares its start
    await the(corners(group).topLeft).should.equal(0)
    // one border between them
    await combobox.styleOf(group, 'border-left-width').should.equal('0px')
    // the last part rounds its end
    await the(corners(group).topRight).should.equal(10)

    await combobox.open()
    // the list's corners are its own
    await the(corners(combobox.content!).topLeft).should.not.equal(0)
    await a11yAudit()
  })

  test("an input group's addon that is a tooltip's trigger still narrows the input's padding", async function () {
    await render(
      <template>
        <InputGroup as |g|>
          <g.Input aria-label="Message" placeholder="Send a message..." />
          <Tooltip as |t|>
            <g.Addon @align="inline-end" {{t.trigger}}>Voice</g.Addon>
            <t.Content>Voice Mode</t.Content>
          </Tooltip>
        </InputGroup>
        <InputGroup as |g|>
          <g.Input aria-label="Plain" placeholder="No addon" />
        </InputGroup>
      </template>,
    )
    const [message, plain] = InputGroupHarness.findAll()
    // pe-1.5 beside the addon
    await message!.styleOf('control', 'padding-right').should.equal('6px')
    // and only there
    await plain!.styleOf('control', 'padding-right').should.not.equal('6px')
    await a11yAudit()
  })
})
